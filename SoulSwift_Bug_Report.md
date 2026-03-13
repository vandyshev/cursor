# SoulSwift Bug Report

Repository: [vandyshev/SoulSwift](https://github.com/vandyshev/SoulSwift)  
Branch analyzed: `main` (after PR #6 "Remove Dream" and PR #7 "Update project" merged)

---

## All Swift Files Found

```
Examples/AppDelegate.swift
Examples/ViewController.swift
Sources/Soul/Classes/Api/Endpoints/SoulApplicationEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulAuthEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulBlocksEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulChatsEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulContactsEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulEventsEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulMeEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulPurchasesEndpoint.swift
Sources/Soul/Classes/Api/Endpoints/SoulUsersEndpoint.swift
Sources/Soul/Classes/Api/Models/AnyCodable/AnyCodable.swift
Sources/Soul/Classes/Api/Models/AnyCodable/AnyDecodable.swift
Sources/Soul/Classes/Api/Models/AnyCodable/AnyEncodable.swift
Sources/Soul/Classes/Api/Models/Domain/Album.swift
Sources/Soul/Classes/Api/Models/Domain/Authorization.swift
Sources/Soul/Classes/Api/Models/Domain/Coordinates.swift
Sources/Soul/Classes/Api/Models/Domain/Gender.swift
Sources/Soul/Classes/Api/Models/Domain/MyUser.swift
Sources/Soul/Classes/Api/Models/Domain/MyUserParameters.swift
Sources/Soul/Classes/Api/Models/Domain/Photo.swift
Sources/Soul/Classes/Api/Models/Domain/SoulCredential.swift
Sources/Soul/Classes/Api/Models/Domain/SoulSwiftError.swift
Sources/Soul/Classes/Api/Models/Requests/AlbumParameters.swift
Sources/Soul/Classes/Api/Models/Requests/Filter.swift
Sources/Soul/Classes/Api/Models/Requests/MergePreference.swift
Sources/Soul/Classes/Api/Models/Requests/PhoneRequestMethod.swift
Sources/Soul/Classes/Api/Models/Requests/PhotoParameters.swift
Sources/Soul/Classes/Api/Models/Requests/ReactionParameters.swift
Sources/Soul/Classes/Api/Models/Requests/Settings.swift
Sources/Soul/Classes/Api/Models/Requests/SoulRequest.swift
Sources/Soul/Classes/Api/Models/Responses/AdditionalInfo.swift
Sources/Soul/Classes/Api/Models/Responses/Bundles.swift
Sources/Soul/Classes/Api/Models/Responses/Chat.swift
Sources/Soul/Classes/Api/Models/Responses/ChatHistoryObject.swift
Sources/Soul/Classes/Api/Models/Responses/ChatMessage.swift
Sources/Soul/Classes/Api/Models/Responses/Contact.swift
Sources/Soul/Classes/Api/Models/Responses/ContactRequest.swift
Sources/Soul/Classes/Api/Models/Responses/EmailCodeRequestResponse.swift
Sources/Soul/Classes/Api/Models/Responses/EmptyResponse.swift
Sources/Soul/Classes/Api/Models/Responses/Endpoint.swift
Sources/Soul/Classes/Api/Models/Responses/Event.swift
Sources/Soul/Classes/Api/Models/Responses/Feature.swift
Sources/Soul/Classes/Api/Models/Responses/Inventory.swift
Sources/Soul/Classes/Api/Models/Responses/InventoryItem.swift
Sources/Soul/Classes/Api/Models/Responses/Meta.swift
Sources/Soul/Classes/Api/Models/Responses/Participant.swift
Sources/Soul/Classes/Api/Models/Responses/PhoneRequestResponse.swift
Sources/Soul/Classes/Api/Models/Responses/Reactions.swift
Sources/Soul/Classes/Api/Models/Responses/Signature.swift
Sources/Soul/Classes/Api/Models/Responses/SoulBundle.swift
Sources/Soul/Classes/Api/Models/Responses/SoulResponse.swift
Sources/Soul/Classes/Api/Models/Responses/SystemDataRepresentation.swift
Sources/Soul/Classes/Api/Models/Responses/User.swift
Sources/Soul/Classes/Api/Providers/SoulAdditionalInfoProviderProtocol.swift
Sources/Soul/Classes/Api/Providers/SoulApiVersionProvider.swift
Sources/Soul/Classes/Api/Providers/SoulAuthorizationProvider.swift
Sources/Soul/Classes/Api/Providers/SoulDateProvider.swift
Sources/Soul/Classes/Api/Providers/SoulDebugProvider.swift
Sources/Soul/Classes/Api/Providers/SoulErrorProvider.swift
Sources/Soul/Classes/Api/Providers/SoulMeProvider.swift
Sources/Soul/Classes/Api/Providers/SoulProvider.swift
Sources/Soul/Classes/Api/Providers/SoulRefreshTokenProvider.swift
Sources/Soul/Classes/Api/Providers/SoulUserAgentVersionProvider.swift
Sources/Soul/Classes/Assemblies/DependencyConfigurator.swift
Sources/Soul/Classes/Assemblies/ProvidersAssembly.swift
Sources/Soul/Classes/Assemblies/ServicesAssembly.swift
Sources/Soul/Classes/Extensions/ResultExtensions.swift
Sources/Soul/Classes/Services/Application/SoulApplicationServiceProtocol.swift
Sources/Soul/Classes/Services/Auth/SoulAuthServiceProtocol.swift
Sources/Soul/Classes/Services/Blocks/SoulBlocksServiceProtocol.swift
Sources/Soul/Classes/Services/Chats/SoulChatsServiceProtocol.swift
Sources/Soul/Classes/Services/Contacts/SoulContactsServiceProtocol.swift
Sources/Soul/Classes/Services/Events/SoulEventsServiceProtocol.swift
Sources/Soul/Classes/Services/Me/SoulMeServiceProtocol.swift
Sources/Soul/Classes/Services/MeAlbums/SoulMeAlbumsServiceProtocol.swift
Sources/Soul/Classes/Services/Purchases/SoulPurchasesServiceProtocol.swift
Sources/Soul/Classes/Services/Storage/StorageServiceProtocol.swift
Sources/Soul/Classes/Services/User/SoulUserServiceProtocol.swift
Sources/Soul/Classes/Services/Users/SoulUsersServiceProtocol.swift
Sources/Soul/Classes/SoulClient.swift
Sources/Soul/Classes/SoulConfiguration.swift
Tests/Core/ApplicationServiceTests.swift
```

**Total: 83 Swift source files**

---

## Bugs and Suspicious Code Patterns

### BUG 1 — `isAuthorized` Logic Error (HIGH severity)

**File:** `Sources/Soul/Classes/Api/Providers/SoulAuthorizationProvider.swift`

```swift
var isAuthorized: Bool {
    let userId = storageService.credential?.me.id ?? storageService.legacyUserId
    let seesionToken = storageService.credential?.authorization.sessionToken ?? storageService.legacySessionToken
    return userId != nil && storageService != nil  // BUG
}
```

**Issues:**

1. **Typo:** `seesionToken` instead of `sessionToken`. This causes the session token to be loaded but never used.
2. **Dead variable:** `seesionToken` is assigned but ignored in the `return` statement.
3. **Always-true check:** `storageService` is a non-optional stored property (`private var storageService: StorageServiceProtocol`), so `storageService != nil` is always `true`.
4. **Missing session token check:** The method only checks `userId != nil`, meaning a user who has a stored `userId` but *no valid session token* will be incorrectly considered authorized. All subsequent authorized requests will generate HMAC signatures with an empty/nil token.

**Fix:**
```swift
var isAuthorized: Bool {
    let userId = storageService.credential?.me.id ?? storageService.legacyUserId
    let sessionToken = storageService.credential?.authorization.sessionToken ?? storageService.legacySessionToken
    return userId != nil && sessionToken != nil
}
```

---

### BUG 2 — Race Condition in Token Refresh (HIGH severity)

**File:** `Sources/Soul/Classes/Api/Providers/SoulRefreshTokenProvider.swift`

```swift
class SoulRefreshTokenProvider: SoulRefreshTokenProviderProtocol {

    var isTokenRefreshing = false               // Accessed from multiple threads
    private var requestStorage: [RefreshTokenCompletion] = []  // Mutated from multiple threads

    func refreshToken(provider: SoulProvider, completion: @escaping RefreshTokenCompletion) {
        if isTokenRefreshing {                  // Thread A reads false
            requestStorage.append(completion)
        } else {
            isTokenRefreshing = true            // Thread B also reads false and sets true
            requestStorage.append(completion)
            requestRefreshToken(provider: provider) { ... }
        }
    }
}
```

**Issue:** `URLSession` data task completion handlers run on background threads. If two concurrent requests both receive a 401 response, both can read `isTokenRefreshing == false` before either writes `true`, resulting in two simultaneous token refresh network calls. The `requestStorage` array can also be mutated concurrently causing data corruption (crash or lost completions).

**Fix:** Protect with a serial `DispatchQueue` or `NSLock`:
```swift
private let lock = NSLock()

func refreshToken(provider: SoulProvider, completion: @escaping RefreshTokenCompletion) {
    lock.lock()
    defer { lock.unlock() }
    if isTokenRefreshing {
        requestStorage.append(completion)
    } else {
        isTokenRefreshing = true
        requestStorage.append(completion)
        // ... start request (must unlock before calling async)
    }
}
```

---

### BUG 3 — Apple Auth Email Decoded as Non-Optional (HIGH severity)

**File:** `Sources/Soul/Classes/Api/Models/Domain/SoulCredential.swift`

```swift
enum AuthMethod: Codable {
    case apple(email: String?, code: String, token: String)  // email is Optional

    init(from decoder: Decoder) throws {
        // ...
        case "apple":
            let email = try container.decode(String.self, forKey: .email)  // BUG: non-optional decode
            let code = try container.decode(String.self, forKey: .appleCode)
            let token = try container.decode(String.self, forKey: .appleToken)
            self = .apple(email: email, code: code, token: token)
    }
}
```

**Issue:** Apple Sign-In allows users to hide their email, making `email` legitimately `nil`. The `encode(to:)` encodes `email` as `null` via `container.encode(email, forKey: .email)`, but `decode` uses `container.decode(String.self, ...)` (non-optional), which **throws** when the stored value is `null`. When a user without an email restarts the app, `storageService.credential` returns `nil` (decode failure), making `SoulRefreshTokenProvider` fail to refresh the token — effectively logging the user out silently.

**Fix:**
```swift
case "apple":
    let email = try container.decodeIfPresent(String.self, forKey: .email)  // Optional decode
    let code = try container.decode(String.self, forKey: .appleCode)
    let token = try container.decode(String.self, forKey: .appleToken)
    self = .apple(email: email, code: code, token: token)
```

---

### BUG 4 — `legacyServerTimeDelta` Never Returns `nil` (MEDIUM severity)

**File:** `Sources/Soul/Classes/Services/Storage/StorageServiceProtocol.swift`

```swift
var legacyServerTimeDelta: TimeInterval? {
    get {
        userDefaults.double(forKey: Constants.legacyServerTimeDeltaKey)  // Returns 0.0 when not set
    }
    // ...
}
```

**Issue:** `UserDefaults.double(forKey:)` returns `0.0` when the key is not present, never returning `nil`. The declared type is `TimeInterval?`, but the getter always returns `Optional.some(0.0)` instead of `Optional.none` when the key has never been set.

**Consequence in `SoulDateProvider`:**
```swift
var currentAdjustedDate: Date {
    guard let delta = serverTimeDelta ?? storageService.legacyServerTimeDelta else {
        return Date()  // This branch is NEVER reached on fresh install
    }
    return Date().addingTimeInterval(delta)  // delta is 0.0 — same as Date(), but semantically wrong
}
```
The fallback `return Date()` path is unreachable. On first launch (no server time sync), the guard always binds `0.0` instead of falling through.

**Fix:** Use `object(forKey:)` to distinguish "not set" from `0.0`:
```swift
var legacyServerTimeDelta: TimeInterval? {
    get {
        return userDefaults.object(forKey: Constants.legacyServerTimeDeltaKey) as? TimeInterval
    }
    // ...
}
```

---

### BUG 5 — Duplicate `chatId` as Query Parameter (MEDIUM severity)

**File:** `Sources/Soul/Classes/Services/Chats/SoulChatsServiceProtocol.swift`

```swift
func getChat(withChatId chatId: String, completion: @escaping SoulResult<Chat>.Completion) {
    let queryParameters = [
        "chatId": chatId          // BUG: chatId also embedded in the URL path below
    ]
    let request = SoulRequest(
        soulEndpoint: SoulChatsEndpoint.chatId(chatId: chatId),  // Path: /chats/{chatId}
        queryParameters: queryParameters,  // Adds redundant ?chatId=...
        needAuthorization: true
    )
    // ...
}

func editChat(withChatId chatId: String, myStatus: String, completion: ...) {
    // ...
    request.setQueryParameters(["chatId": chatId])  // BUG: same issue here
    // Endpoint path is /chats/{chatId}
}
```

**Issue:** `chatId` is already interpolated into the URL path by `SoulChatsEndpoint.chatId(chatId:)` (which returns `/chats/\(chatId)`). Adding it again as a query parameter results in URLs like `/chats/abc123?chatId=abc123`. This is redundant and may cause unexpected server behavior.

**Fix:** Remove the `queryParameters` from `getChat` and the `setQueryParameters` call from `editChat`.

---

### BUG 6 — `transform` Called Twice in Two-Argument `map` (MEDIUM severity)

**File:** `Sources/Soul/Classes/Extensions/ResultExtensions.swift`

```swift
func map<NewSuccess1, NewSuccess2>(_ transform: (Success) -> (NewSuccess1?, NewSuccess2?)) -> Result<(NewSuccess1, NewSuccess2), Failure> {
    switch self {
    case .success(let response):
        if let newSuccess0 = transform(response).0, let newSuccess1 = transform(response).1 {
            //                  ^^^^^^^^^^^^^^^^                        ^^^^^^^^^^^^^^^^
            //                  Called TWICE — double work, inconsistent if transform has side effects
            return .success((newSuccess0, newSuccess1))
        } else {
            return .failure(...)
        }
    // ...
    }
}
```

**Issue:** `transform(response)` is invoked twice. While this is not a crash bug for pure transforms like `{ ($0.user, $0.events) }`, it is a code correctness issue: if `newSuccess0` is non-nil but `newSuccess1` is nil on the second call (or vice versa due to any stateful transform), the result is inconsistent. It also performs double the work.

**Fix:**
```swift
let transformed = transform(response)
if let newSuccess0 = transformed.0, let newSuccess1 = transformed.1 {
    return .success((newSuccess0, newSuccess1))
}
```

---

### BUG 7 — `lastSentRequest` Return Type Mismatch (MEDIUM severity)

**File:** `Sources/Soul/Classes/Services/Contacts/SoulContactsServiceProtocol.swift`

```swift
// Protocol declares ContactRequest? (success with nil is valid)
func lastSentRequest(chatId: String, completion: @escaping SoulResult<ContactRequest?>.Completion)

// Implementation:
func lastSentRequest(chatId: String, completion: @escaping SoulResult<ContactRequest?>.Completion) {
    // ...
    soulProvider.request(request) { (result: Result<SoulResponse, SoulSwiftError>) in
        completion(result.map { $0.request })  // Custom map converts nil -> .failure(transformError)
    }
}
```

**Issue:** The protocol signature promises `SoulResult<ContactRequest?>` — meaning `.success(nil)` is a valid result (e.g., no last sent request exists). But the custom `map { $0.request }` extension converts a `nil` response field into `.failure(.transformError(...))` rather than `.success(nil)`. A consumer checking `if case .success(let req) = result` and expecting `req` to be `nil` will never see that case; instead they get an unexpected failure.

**Fix:** Use a direct transform that allows nil success:
```swift
completion(.success(
    result.map { $0.request }
        .map { Optional($0) }  // lift to optional success
        ?? nil                 // or handle nil as success(nil)
))
```
Or provide a separate `mapOptional` extension that returns `.success(nil)` instead of `.failure` when the transform returns `nil`.

---

### BUG 8 — `SoulClient.soulConfiguration` Force-Unwrap Crash Risk (MEDIUM severity)

**File:** `Sources/Soul/Classes/SoulClient.swift` and `Sources/Soul/Classes/Api/Models/Requests/SoulRequest.swift`

```swift
// SoulClient.swift
private(set) var soulConfiguration: SoulConfiguration!  // Implicitly unwrapped optional

// SoulRequest.swift
init(baseURL: String = SoulClient.shared.soulConfiguration.baseURL, ...)
//                                       ^^^^^^^^^^^^^^^^ crashes if setup() not called
```

**Issue:** `SoulConfiguration!` is an implicitly unwrapped optional. If any service method is called before `SoulClient.shared.setup(withSoulConfiguration:)`, evaluating the default parameter `SoulClient.shared.soulConfiguration.baseURL` causes a fatal crash. There is no guard or precondition check.

**Fix:** Add a precondition or use a proper Optional:
```swift
init(baseURL: String = SoulClient.shared.soulConfiguration?.baseURL ?? "",
     ...) {
    precondition(!baseURL.isEmpty, "SoulClient must be configured before making requests")
    ...
}
```

---

### BUG 9 — `logout` Always Reports Success (LOW severity)

**File:** `Sources/Soul/Classes/Services/Auth/SoulAuthServiceProtocol.swift`

```swift
func logout(full: Bool?, completion: @escaping SoulResult<Void>.Completion) {
    var request = SoulRequest(httpMethod: .POST, soulEndpoint: SoulAuthEndpoint.logout, needAuthorization: true)
    request.setQueryParameters(["full": full])
    soulProvider.request(request, retryCount: 0) { [weak self] (_: Result<SoulResponse, SoulSwiftError>) in
        self?.deauthorize()
        completion(.success(()))  // BUG: ignores server response — always succeeds
    }
}
```

**Issue:** The response from the logout endpoint is completely ignored (`_` parameter). Even if the server returns a network error, `deauthorize()` is called and `.success(())` is returned to the caller. The caller can never detect logout failures.

While the comment `// Please use deauthorize if error` suggests this is intentional for the deauthorize path, the `logout` function itself should propagate server errors so callers can act on them (e.g., retry, log, alert).

---

### BUG 10 — `StorageService.credential` Setter Uses Wrong Variable (LOW severity)

**File:** `Sources/Soul/Classes/Services/Storage/StorageServiceProtocol.swift`

```swift
var credential: SoulCredential? {
    get { return fetchObject(for: Constants.credential) }
    set {
        if let value = newValue {           // Unwraps newValue into `value`
            save(object: newValue, for: Constants.credential)  // BUG: passes `newValue` (Optional), not `value`
        } else {
            removeObject(for: Constants.credential)
        }
    }
}
```

**Issue:** `value` (the unwrapped `SoulCredential`) is bound but `newValue` (the `SoulCredential?`) is passed to `save(object:for:)`. Swift's `JSONEncoder` encodes `Optional.some(x)` identically to `x`, so there is no immediate functional regression — but it is semantically incorrect. If encoding behavior changes or the generic parameter is inspected by reflection, the optional wrapper could cause issues. `value` should be used instead.

**Fix:**
```swift
if let value = newValue {
    save(object: value, for: Constants.credential)
}
```

---

## Summary Table

| # | File | Severity | Type | Description |
|---|------|----------|------|-------------|
| 1 | `SoulAuthorizationProvider.swift` | **HIGH** | Logic Error | `isAuthorized` ignores session token; `storageService != nil` always true |
| 2 | `SoulRefreshTokenProvider.swift` | **HIGH** | Race Condition | `isTokenRefreshing` and `requestStorage` unsynchronized across threads |
| 3 | `SoulCredential.swift` | **HIGH** | Crash / Silent Logout | Apple auth email decoded as non-optional; throws on nil email |
| 4 | `StorageServiceProtocol.swift` | **MEDIUM** | Logic Error | `legacyServerTimeDelta` always returns `0.0` instead of `nil` |
| 5 | `SoulChatsServiceProtocol.swift` | **MEDIUM** | Wrong API Request | `chatId` duplicated in both URL path and query params |
| 6 | `ResultExtensions.swift` | **MEDIUM** | Correctness / Perf | Two-argument `map` calls `transform(response)` twice |
| 7 | `SoulContactsServiceProtocol.swift` | **MEDIUM** | Type Mismatch | `lastSentRequest` converts nil response to failure, not `success(nil)` |
| 8 | `SoulClient.swift` / `SoulRequest.swift` | **MEDIUM** | Crash Risk | Force-unwrap of `soulConfiguration!` before `setup()` called |
| 9 | `SoulAuthServiceProtocol.swift` | **LOW** | Error Handling | `logout` always calls `completion(.success(()))`, ignores network errors |
| 10 | `StorageServiceProtocol.swift` | **LOW** | Wrong Variable | Credential setter passes optional `newValue` instead of unwrapped `value` |

---

## PR Analysis

### PR #6 — "Remove Dream" (3,077 deletions, 99 additions)
Removed the entire `Sources/Dream/` module including:
- WebSocket chat client (Starscream-based)
- Moya-based networking layer
- Chat tests (`ChatApiTests`, `ChatMappingTests`, `ChatClientTests`)

This PR left the main `Sources/Soul/` module intact. The bugs above are all in the surviving Soul module code, not in the removed Dream code.

### PR #7 — "Update project" (77 additions, 96 deletions)
Updated tooling dependencies only (Gemfile, Gemfile.lock, Podfile.lock, README.md). No Swift source changes. No new bugs introduced.
