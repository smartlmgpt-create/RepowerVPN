package io.polyvpn;

final class MozillaOAuthConfig {
    static final String CLIENT_ID = "5882386c6d801776"; // Mozilla VPN Client ID
    static final String AUTHORIZATION_ENDPOINT = "https://accounts.firefox.com/authorization";
    static final String TOKEN_ENDPOINT = "https://api.accounts.firefox.com/v1/oauth/token";
    static final String SCOPES = "profile https://identity.mozilla.com/apps/vpn";
    static final String REDIRECT_URI = "io.repower.vpn:/oauth2redirect";

    private MozillaOAuthConfig() {}
    
    // 🔥 این متد باعث می‌شود دکمه سبز و فعال شود
    static boolean isConfigured() { return true; }
}