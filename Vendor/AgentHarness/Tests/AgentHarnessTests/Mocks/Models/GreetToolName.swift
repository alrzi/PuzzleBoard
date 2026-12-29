import AgentHarnessAPI

enum GreetToolName: String, AgentToolName {
    typealias Owner = GreetTool

    case greet
}
