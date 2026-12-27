import Testing

import FunctionTools



@Suite("`constant` — generator and transformer")
struct ConstantTests {

    @Test("A generator keeps the value supplied at creation")
    func capturesValue() {
        var point = Point(x: 1, y: 2)
        let makePoint: Generator<Point> = constant(point)
        point = Point(x: 3, y: 4)
        let makeOtherPoint: Generator<Point> = constant(point)

        #expect(makePoint() == Point(x: 1, y: 2))
        #expect(makeOtherPoint() == point)
    }


    @Test("Repeated calls return the same reference")
    func preservesIdentity() {
        let token = Token()
        let makeToken: Generator<Token> = constant(token)

        let first = makeToken()
        #expect(first === token)
        #expect(makeToken() === first)
    }


    @Test("A preview translator ignores the text it receives")
    func ignoresInput() {
        let translate: Transformer<String, String> = constant("Preview")

        #expect(["Hello", "", "World"].map(translate) == ["Preview", "Preview", "Preview"])
    }


    @Test("Mapping to a constant nil preserves one result per input")
    func mapsToOptionalOfAnotherType() {
        let results: [String?] = [1, 2, 3].map(constant(nil))

        #expect(results == [nil, nil, nil])
    }
}
