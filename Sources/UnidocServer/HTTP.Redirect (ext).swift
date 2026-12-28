import HTTP
import Unidoc
import UnidocRender
import URI

extension HTTP.Redirect {
    @inlinable public static var login: Self {
        .temporary("\(Unidoc.ServerRoot.login)")
    }

    /// Redirects to the login page, preserving `path` so the user returns there after
    /// authenticating. `path` is ignored if it is not a same-origin path.
    public static func login(from path: URI) -> Self {
        let path: URI = path.isReturnPath ? path : Unidoc.ServerRoot.account.uri
        return .temporary("\(Unidoc.ServerRoot.login)?from=\(path.returnPathEncoded)")
    }
}
