public protocol AgentToolName<Owner>: RawRepresentable where RawValue == String {
    associatedtype Owner
}
