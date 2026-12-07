package io.polyvpn;

public final class OAuthPkceSelfTest {
    private OAuthPkceSelfTest() {}

    public static void main(String[] args) throws Exception {
        String verifier = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk";
        String expectedChallenge = "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM";
        if (!expectedChallenge.equals(OAuthPkce.challenge(verifier))) {
            throw new AssertionError("RFC 7636 S256 vector mismatch");
        }

        String generated = OAuthPkce.createVerifier();
        if (generated.length() != 43 || !generated.matches("[A-Za-z0-9_-]+")) {
            throw new AssertionError("Generated verifier is not valid base64url");
        }
        String firstState = OAuthPkce.createState();
        String secondState = OAuthPkce.createState();
        if (firstState.equals(secondState) || !OAuthPkce.matches(firstState, firstState)
                || OAuthPkce.matches(firstState, secondState)) {
            throw new AssertionError("OAuth state validation failed");
        }
        System.out.println("PKCE S256 vector, verifier format, and state comparison: OK");
    }
}
