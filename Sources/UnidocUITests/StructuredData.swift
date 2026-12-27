import HTML
import HTTP
import ISO
import Testing
import Unidoc
import UnidocQueries
import UnidocRecords
import UnidocRender
import UnidocUI
import UnixTime

@Suite struct StructuredData {
    private struct StubVertexPage: Unidoc.VertexPage, Unidoc.DynamicPage {
        let context: Unidoc.PeripheralPageContext
        var sidebar: String { "" }
        var title: String { "Stub" }

        func main(_ main: inout HTML.ContentEncoder, format _: Unidoc.RenderFormat) {
            main[.p] = "Body"
        }
    }

    private static func makeContext() -> Unidoc.PeripheralPageContext {
        let volume: Unidoc.VolumeMetadata = .init(
            id: .init(package: 1, version: 0),
            symbol: .init(package: "example", version: "1.0.0"),
            latest: true,
            realm: nil
        )
        return .init(
            canonical: nil,
            principal: volume,
            secondary: [],
            packages: [],
            vertices: .init(secondary: [])
        )
    }

    private static func makeFormat(preview: Bool) -> Unidoc.RenderFormat {
        .init(
            access: .enforced,
            assets: .cloudfront,
            origin: .https(host: preview ? "localhost" : "swiftinit.org", port: 443),
            preview: preview,
            username: nil,
            locale: .init(language: .en),
            theme: nil,
            time: .zero
        )
    }

    private static func html(of resource: HTTP.Resource) -> String {
        guard
        case .binary(let bytes)? = resource.content?.body else {
            return ""
        }
        return String.init(decoding: bytes, as: Unicode.UTF8.self)
    }

    @Test func productionVertexPageIsGated() {
        let page: StubVertexPage = .init(context: Self.makeContext())
        let rendered: String = Self.html(
            of: page.resource(format: Self.makeFormat(preview: false))
        )

        #expect(rendered.contains("<script type='application/ld+json'>"))
        #expect(!rendered.contains("type='ld+json'"))
        #expect(rendered.contains("\"@context\":\"https://schema.org\""))
        #expect(rendered.contains("\"@type\":\"Article\""))
        #expect(rendered.contains("\"isAccessibleForFree\":false"))
        #expect(
            rendered.contains(
                """
                \"hasPart\":{\"@type\":\"WebPageElement\",\"isAccessibleForFree\":false,\"cssSelector\":\".gated\"}
                """
            )
        )
        #expect(rendered.contains("<main class='gated'>"))
    }

    @Test func previewVertexPageIsNotGated() {
        let page: StubVertexPage = .init(context: Self.makeContext())
        let rendered: String = Self.html(
            of: page.resource(format: Self.makeFormat(preview: true))
        )

        #expect(rendered.contains("<script type='application/ld+json'>"))
        #expect(!rendered.contains("isAccessibleForFree"))
        #expect(!rendered.contains("hasPart"))
        #expect(!rendered.contains("<main class='gated'>"))
        #expect(rendered.contains("<main>"))
    }

    @Test func notFoundPageIsNotGated() {
        let context: Unidoc.PeripheralPageContext = Self.makeContext()
        let endpoint: Unidoc.DocsEndpoint = .init(
            query: .init(
                volume: .init("example"),
                vertex: .init(stem: "missing", hash: nil)
            )
        )
        let response: HTTP.ServerResponse = endpoint.failure(
            matches: [],
            tree: nil,
            with: context,
            format: Self.makeFormat(preview: false)
        )
        guard
        case .resource(let resource, status: 404) = response else {
            Issue.record("Expected 404 resource response")
            return
        }

        let rendered: String = Self.html(of: resource)

        #expect(rendered.contains("<script type='application/ld+json'>"))
        #expect(!rendered.contains("isAccessibleForFree"))
        #expect(!rendered.contains("hasPart"))
        #expect(!rendered.contains("<main class='gated'>"))
        #expect(rendered.contains("<main>"))
    }
}
