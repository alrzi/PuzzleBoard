// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

/// The save closure must move the temporary file before the session delegate returns.
package final class BackgroundDownloader: BackgroundDownloading {
    private let session: URLSession
    private let sources: [URL]
    package let events: AsyncStream<BackgroundDownloadEvent>

    package init(
        configuration: URLSessionConfiguration,
        sources: [URL],
        save: @escaping @Sendable (URL, Int) throws -> Void,
    ) {
        self.sources = sources
        let stream = AsyncStream<BackgroundDownloadEvent>.makeStream()
        events = stream.stream
        let delegate = SessionDelegate(save: save, output: stream.continuation)
        configuration.httpMaximumConnectionsPerHost = 3
        session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
    }

    deinit { session.finishTasksAndInvalidate() }

    package func synchronizeTransfers(paused: Bool) async -> [Int: Int64] {
        var active: [Int: Int64] = [:]
        for task in await session.allTasks {
            guard let index = Int(task.taskDescription ?? ""), sources.indices.contains(index),
                  active[index] == nil
            else {
                task.cancel()
                continue
            }
            if paused, task.state == .running {
                task.suspend()
            }
            else if !paused, task.state == .suspended {
                task.resume()
            }
            active[index] = max(0, task.countOfBytesReceived)
        }
        return active
    }

    package func cancelAll() async {
        for task in await session.allTasks {
            task.cancel()
        }
    }

    package func download(_ index: Int) {
        let task = session.downloadTask(with: sources[index])
        task.taskDescription = String(index)
        task.resume()
    }
}

private extension BackgroundDownloader {
    final class SessionDelegate: NSObject, URLSessionDownloadDelegate {
        private let save: @Sendable (URL, Int) throws -> Void
        private let output: AsyncStream<BackgroundDownloadEvent>.Continuation

        init(
            save: @escaping @Sendable (URL, Int) throws -> Void,
            output: AsyncStream<BackgroundDownloadEvent>.Continuation,
        ) {
            self.save = save
            self.output = output
        }

        func urlSession(
            _: URLSession,
            downloadTask: URLSessionDownloadTask,
            didWriteData bytes: Int64,
            totalBytesWritten total: Int64,
            totalBytesExpectedToWrite _: Int64,
        ) {
            guard total / 262_144 != (total - bytes) / 262_144,
                  let index = Int(downloadTask.taskDescription ?? "")
            else {
                return
            }
            output.yield(.progress(index: index, bytes: total))
        }

        func urlSession(_: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
            guard let index = Int(downloadTask.taskDescription ?? "") else {
                return
            }
            do {
                guard let response = downloadTask.response as? HTTPURLResponse,
                      [200, 206].contains(response.statusCode)
                else {
                    throw URLError(.badServerResponse)
                }
                try save(location, index)
                output.yield(.completed(index: index))
            }
            catch {
                output.yield(.failed(index: index))
            }
        }

        func urlSession(_: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
            guard error != nil, let index = Int(task.taskDescription ?? "") else {
                return
            }
            output.yield(.failed(index: index))
        }

        func urlSessionDidFinishEvents(forBackgroundURLSession _: URLSession) {
            output.yield(.finishedBackgroundEvents)
        }

        func urlSession(_: URLSession, didBecomeInvalidWithError _: (any Error)?) {
            output.finish()
        }
    }
}
