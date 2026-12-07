.class Lio/polyvpn/MainActivity$6;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljavax/net/ssl/HostnameVerifier;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity;->openUrl(Ljava/lang/String;Z)Ljavax/net/ssl/HttpsURLConnection;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/MainActivity;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity;)V
    .locals 0

    .line 227
    iput-object p1, p0, Lio/polyvpn/MainActivity$6;->this$0:Lio/polyvpn/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public verify(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z
    .locals 2

    .line 231
    :try_start_0
    invoke-interface {p2}, Ljavax/net/ssl/SSLSession;->getPeerCertificates()[Ljava/security/cert/Certificate;

    move-result-object v0

    .line 232
    iget-object v1, p0, Lio/polyvpn/MainActivity$6;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v1}, Lio/polyvpn/MainActivity;->access$400(Lio/polyvpn/MainActivity;)Ljava/security/cert/X509Certificate;

    move-result-object v1

    if-eqz v1, :cond_0

    array-length v1, v0

    if-lez v1, :cond_0

    const/4 v1, 0x0

    aget-object v0, v0, v1

    check-cast v0, Ljava/security/cert/X509Certificate;

    iget-object v1, p0, Lio/polyvpn/MainActivity$6;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v1}, Lio/polyvpn/MainActivity;->access$400(Lio/polyvpn/MainActivity;)Ljava/security/cert/X509Certificate;

    move-result-object v1

    invoke-static {v0, v1}, Lio/polyvpn/NotifyJob;->spkiMatches(Ljava/security/cert/X509Certificate;Ljava/security/cert/X509Certificate;)Z

    move-result v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz v0, :cond_0

    const/4 p1, 0x1

    return p1

    .line 235
    :catch_0
    :cond_0
    invoke-static {}, Ljavax/net/ssl/HttpsURLConnection;->getDefaultHostnameVerifier()Ljavax/net/ssl/HostnameVerifier;

    move-result-object v0

    invoke-interface {v0, p1, p2}, Ljavax/net/ssl/HostnameVerifier;->verify(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z

    move-result p1

    return p1
.end method
