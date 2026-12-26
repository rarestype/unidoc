extension Unidoc {
    @frozen public struct DatabaseSettings {
        public let access: AccessControl

        public var apiLimitInterval: Duration
        public var apiLimitPerReset: Int

        /// GitHub user IDs that should receive administrator privileges when they register
        /// for the first time. Existing accounts keep the level stored in the database.
        public var administrators: Set<UInt32>

        @inlinable public init(access: AccessControl) {
            self.access = access

            self.apiLimitInterval = .seconds(15)
            self.apiLimitPerReset = 1
            self.administrators = []
        }
    }
}
extension Unidoc.DatabaseSettings {
    @inlinable public init(
        access: Unidoc.AccessControl,
        configure: (inout Self) throws -> Void
    ) rethrows {
        self.init(access: access)
        try configure(&self)
    }
}
