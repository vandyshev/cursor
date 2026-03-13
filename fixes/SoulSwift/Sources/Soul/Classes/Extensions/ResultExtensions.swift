import Foundation

extension Result where Success == SoulResponse, Failure == SoulSwiftError {
    func map<NewSuccess>(_ transform: (Success) -> NewSuccess?) -> Result<NewSuccess, Failure> {
        switch self {
        case .success(let response):
            if let newSuccess = transform(response) {
                return .success(newSuccess)
            } else {
                return .failure(SoulSwiftError.transformError(TransformError(from: Success.self, to: NewSuccess.self)))
            }
        case .failure(let error):
            return .failure(error)
        }
    }

    func map<NewSuccess1, NewSuccess2>(_ transform: (Success) -> (NewSuccess1?, NewSuccess2?)) -> Result<(NewSuccess1, NewSuccess2), Failure> {
        switch self {
        case .success(let response):
            // FIX: was `transform(response).0` and `transform(response).1` — two separate calls,
            // evaluating the closure twice. Cache the result in a local constant first.
            let transformed = transform(response)
            if let newSuccess0 = transformed.0, let newSuccess1 = transformed.1 {
                return .success((newSuccess0, newSuccess1))
            } else {
                return .failure(SoulSwiftError.transformError(TransformError(from: Success.self, to: NewSuccess1.self, NewSuccess2.self)))
            }
        case .failure(let error):
            return .failure(error)
        }
    }
}
