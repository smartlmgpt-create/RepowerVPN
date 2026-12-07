# Mozilla account sign-in scaffold

The app contains a provider-hosted OAuth Authorization Code flow with PKCE S256, state validation, an Android callback URI, local login state, and encrypted token storage. The UI never collects a Mozilla or Google password. The browser or Mozilla-hosted page controls which sign-in methods are available; Google sign-in is shown only if Mozilla offers it for the authorized client.

## Deliberately disabled until authorized

`java_src/MozillaOAuthConfig.java` has empty client ID, authorization endpoint, token endpoint, and scope values. The login button stays disabled until Mozilla has authorized a client for RepowerVPN and the official values are configured in a signed APK. The configured redirect URI is:

```text
io.repower.vpn:/oauth2redirect
```

Register that exact redirect with the identity provider before enabling sign-in. Do not copy the Firefox Android client ID or its redirect settings, and do not put a client secret in the APK. OAuth values must not be changed by remote content packs.

The callback verifies the expected redirect, a short-lived PKCE verifier, and an unpredictable `state` value before exchanging the authorization code. Access and refresh tokens are encrypted with AES-GCM using a key held by Android Keystore. Tokens are never sent to JavaScript or written to logs. If the provider issues a refresh token, the app attempts an automatic refresh after the access token expires; if refresh fails, the user must sign in again. Sign-out clears local tokens and prevents an in-flight refresh from restoring them; it does not claim to revoke the provider's browser session.

## VPN entitlement is a separate integration

Mozilla account authentication does not create a RepowerVPN account, issue server configuration, or grant a 50 GB monthly VPN allowance. The app does not display or promise a quota. A real subscription integration requires an official service API, documented entitlement rules, server-side authorization, and permission to use that service. Email/Google authentication methods must likewise be offered by the authorized Mozilla sign-in page; the app must not collect those credentials itself.

After authorization, configure only the client ID, HTTPS authorization and token endpoints, scopes, and exact redirect URI supplied for RepowerVPN. Then test authorization denial, callback replay/state mismatch, expired codes, token expiry, key loss, and local sign-out before enabling the flow for users.
