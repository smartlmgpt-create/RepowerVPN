.class Lio/polyvpn/NotifyJob$3;
.super Ljava/lang/Object;
.source "NotifyJob.java"

# interfaces
.implements Ljavax/net/ssl/X509TrustManager;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/NotifyJob;->ssl(Landroid/content/Context;)Ljavax/net/ssl/SSLContext;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$c:Landroid/content/Context;

.field final synthetic val$mine:Ljava/security/cert/X509Certificate;

.field final synthetic val$system:Ljavax/net/ssl/X509TrustManager;


# direct methods
.method constructor <init>(Ljava/security/cert/X509Certificate;Landroid/content/Context;Ljavax/net/ssl/X509TrustManager;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 202
    iput-object p1, p0, Lio/polyvpn/NotifyJob$3;->val$mine:Ljava/security/cert/X509Certificate;

    iput-object p2, p0, Lio/polyvpn/NotifyJob$3;->val$c:Landroid/content/Context;

    iput-object p3, p0, Lio/polyvpn/NotifyJob$3;->val$system:Ljavax/net/ssl/X509TrustManager;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public checkClientTrusted([Ljava/security/cert/X509Certificate;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/security/cert/CertificateException;
        }
    .end annotation

    .line 205
    new-instance p1, Ljava/security/cert/CertificateException;

    const-string p2, "no"

    invoke-direct {p1, p2}, Ljava/security/cert/CertificateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method public checkServerTrusted([Ljava/security/cert/X509Certificate;Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/security/cert/CertificateException;
        }
    .end annotation

    if-eqz p1, :cond_0

    .line 210
    array-length v0, p1

    if-lez v0, :cond_0

    const/4 v0, 0x0

    aget-object v0, p1, v0

    iget-object v1, p0, Lio/polyvpn/NotifyJob$3;->val$mine:Ljava/security/cert/X509Certificate;

    invoke-static {v0, v1}, Lio/polyvpn/NotifyJob;->spkiMatches(Ljava/security/cert/X509Certificate;Ljava/security/cert/X509Certificate;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 211
    :cond_0
    iget-object v0, p0, Lio/polyvpn/NotifyJob$3;->val$c:Landroid/content/Context;

    iget-object v1, p0, Lio/polyvpn/NotifyJob$3;->val$system:Ljavax/net/ssl/X509TrustManager;

    invoke-static {v0, v1, p1, p2}, Lio/polyvpn/NotifyJob;->checkWithExtra(Landroid/content/Context;Ljavax/net/ssl/X509TrustManager;[Ljava/security/cert/X509Certificate;Ljava/lang/String;)V

    return-void
.end method

.method public getAcceptedIssuers()[Ljava/security/cert/X509Certificate;
    .locals 1

    .line 216
    iget-object v0, p0, Lio/polyvpn/NotifyJob$3;->val$system:Ljavax/net/ssl/X509TrustManager;

    if-eqz v0, :cond_0

    invoke-interface {v0}, Ljavax/net/ssl/X509TrustManager;->getAcceptedIssuers()[Ljava/security/cert/X509Certificate;

    move-result-object v0

    return-object v0

    :cond_0
    const/4 v0, 0x0

    new-array v0, v0, [Ljava/security/cert/X509Certificate;

    return-object v0
.end method
