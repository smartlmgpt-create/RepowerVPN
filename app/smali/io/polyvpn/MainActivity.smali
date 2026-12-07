.class public Lio/polyvpn/MainActivity;
.super Landroid/app/Activity;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lio/polyvpn/MainActivity$Bridge;
    }
.end annotation


# static fields
.field static final POOL:Ljava/util/concurrent/ExecutorService;

.field private static final REQ_PICK:I = 0x4d

.field private static final REQ_VPN:I = 0x7d1

.field private static coreReady:Z

.field static current:Lio/polyvpn/MainActivity;


# instance fields
.field private base:Ljava/lang/String;

.field private configJson:Ljava/lang/String;

.field private pendingConfig:Ljava/lang/String;

.field private pendingName:Ljava/lang/String;

.field private pickCb:Landroid/webkit/ValueCallback;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/webkit/ValueCallback<",
            "[",
            "Landroid/net/Uri;",
            ">;"
        }
    .end annotation
.end field

.field private pin:Ljava/security/cert/X509Certificate;

.field private pinned:Ljavax/net/ssl/SSLContext;

.field private final ui:Landroid/os/Handler;

.field private web:Landroid/webkit/WebView;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc

    .line 257
    invoke-static {v0}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Lio/polyvpn/MainActivity;->POOL:Ljava/util/concurrent/ExecutorService;

    const/4 v0, 0x0

    .line 258
    sput-boolean v0, Lio/polyvpn/MainActivity;->coreReady:Z

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    .line 45
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 54
    const-string v0, "{}"

    iput-object v0, p0, Lio/polyvpn/MainActivity;->configJson:Ljava/lang/String;

    .line 56
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lio/polyvpn/MainActivity;->ui:Landroid/os/Handler;

    return-void
.end method

.method static synthetic access$100(Lio/polyvpn/MainActivity;)Landroid/webkit/ValueCallback;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->pickCb:Landroid/webkit/ValueCallback;

    return-object p0
.end method

.method static synthetic access$1000(Lio/polyvpn/MainActivity;Ljava/lang/String;ILjava/lang/String;)V
    .locals 0

    .line 45
    invoke-direct {p0, p1, p2, p3}, Lio/polyvpn/MainActivity;->respond(Ljava/lang/String;ILjava/lang/String;)V

    return-void
.end method

.method static synthetic access$102(Lio/polyvpn/MainActivity;Landroid/webkit/ValueCallback;)Landroid/webkit/ValueCallback;
    .locals 0

    .line 45
    iput-object p1, p0, Lio/polyvpn/MainActivity;->pickCb:Landroid/webkit/ValueCallback;

    return-object p1
.end method

.method static synthetic access$1102(Lio/polyvpn/MainActivity;Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 45
    iput-object p1, p0, Lio/polyvpn/MainActivity;->pendingConfig:Ljava/lang/String;

    return-object p1
.end method

.method static synthetic access$1202(Lio/polyvpn/MainActivity;Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 45
    iput-object p1, p0, Lio/polyvpn/MainActivity;->pendingName:Ljava/lang/String;

    return-object p1
.end method

.method static synthetic access$1300(Lio/polyvpn/MainActivity;)V
    .locals 0

    .line 45
    invoke-direct {p0}, Lio/polyvpn/MainActivity;->startVpn()V

    return-void
.end method

.method static synthetic access$200(Lio/polyvpn/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 45
    invoke-direct {p0, p1}, Lio/polyvpn/MainActivity;->open(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    return-object p0
.end method

.method static synthetic access$400(Lio/polyvpn/MainActivity;)Ljava/security/cert/X509Certificate;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->pin:Ljava/security/cert/X509Certificate;

    return-object p0
.end method

.method static synthetic access$500(Lio/polyvpn/MainActivity;)Ljava/lang/String;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->configJson:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic access$600(Lio/polyvpn/MainActivity;)Ljava/lang/String;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->base:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;
    .locals 0

    .line 45
    iget-object p0, p0, Lio/polyvpn/MainActivity;->ui:Landroid/os/Handler;

    return-object p0
.end method

.method static synthetic access$800(Ljava/io/InputStream;)[B
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 45
    invoke-static {p0}, Lio/polyvpn/MainActivity;->readAll(Ljava/io/InputStream;)[B

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$900(Lio/polyvpn/MainActivity;Ljava/lang/String;Z)[B
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 45
    invoke-direct {p0, p1, p2}, Lio/polyvpn/MainActivity;->download(Ljava/lang/String;Z)[B

    move-result-object p0

    return-object p0
.end method

.method static copyFile(Ljava/io/File;Ljava/io/File;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 325
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 326
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    const/high16 p1, 0x10000

    .line 328
    :try_start_0
    new-array p1, p1, [B

    .line 330
    :goto_0
    invoke-virtual {v0, p1}, Ljava/io/FileInputStream;->read([B)I

    move-result v1

    if-lez v1, :cond_0

    const/4 v2, 0x0

    invoke-virtual {p0, p1, v2, v1}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 332
    :cond_0
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 333
    invoke-virtual {p0}, Ljava/io/FileOutputStream;->close()V

    return-void

    :catchall_0
    move-exception p1

    .line 332
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 333
    invoke-virtual {p0}, Ljava/io/FileOutputStream;->close()V

    .line 334
    goto :goto_2

    :goto_1
    throw p1

    :goto_2
    goto :goto_1
.end method

.method private download(Ljava/lang/String;Z)[B
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "http "

    .line 374
    invoke-virtual {p0, p1, p2}, Lio/polyvpn/MainActivity;->openUrl(Ljava/lang/String;Z)Ljavax/net/ssl/HttpsURLConnection;

    move-result-object p1

    .line 376
    :try_start_0
    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result p2

    const/16 v1, 0xc8

    if-ne p2, v1, :cond_1

    .line 378
    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p2

    invoke-static {p2}, Lio/polyvpn/MainActivity;->readAll(Ljava/io/InputStream;)[B

    move-result-object p2

    .line 379
    array-length v0, p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const/16 v1, 0x40

    if-lt v0, v1, :cond_0

    .line 382
    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    return-object p2

    .line 379
    :cond_0
    :try_start_1
    new-instance p2, Ljava/lang/Exception;

    const-string v0, "empty"

    invoke-direct {p2, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 377
    :cond_1
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {v1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    move-exception p2

    .line 382
    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 383
    throw p2
.end method

.method static emit(Ljava/lang/String;)V
    .locals 3

    .line 173
    sget-object v0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    if-nez v0, :cond_0

    return-void

    .line 175
    :cond_0
    iget-object v1, v0, Lio/polyvpn/MainActivity;->ui:Landroid/os/Handler;

    new-instance v2, Lio/polyvpn/MainActivity$5;

    invoke-direct {v2, v0, p0}, Lio/polyvpn/MainActivity$5;-><init>(Lio/polyvpn/MainActivity;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method static iconPng(Landroid/graphics/drawable/Drawable;)Ljava/lang/String;
    .locals 4

    .line 831
    sget-object v0, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    const/16 v1, 0x40

    invoke-static {v1, v1, v0}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v0

    .line 832
    new-instance v2, Landroid/graphics/Canvas;

    invoke-direct {v2, v0}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    const/4 v3, 0x0

    .line 833
    invoke-virtual {p0, v3, v3, v1, v1}, Landroid/graphics/drawable/Drawable;->setBounds(IIII)V

    .line 834
    invoke-virtual {p0, v2}, Landroid/graphics/drawable/Drawable;->draw(Landroid/graphics/Canvas;)V

    .line 835
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 836
    sget-object v1, Landroid/graphics/Bitmap$CompressFormat;->PNG:Landroid/graphics/Bitmap$CompressFormat;

    const/16 v2, 0x64

    invoke-virtual {v0, v1, v2, p0}, Landroid/graphics/Bitmap;->compress(Landroid/graphics/Bitmap$CompressFormat;ILjava/io/OutputStream;)Z

    .line 837
    invoke-virtual {v0}, Landroid/graphics/Bitmap;->recycle()V

    .line 838
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static js(Ljava/lang/String;)V
    .locals 3

    .line 247
    sget-object v0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    if-nez v0, :cond_0

    return-void

    .line 249
    :cond_0
    iget-object v1, v0, Lio/polyvpn/MainActivity;->ui:Landroid/os/Handler;

    new-instance v2, Lio/polyvpn/MainActivity$7;

    invoke-direct {v2, v0, p0}, Lio/polyvpn/MainActivity$7;-><init>(Lio/polyvpn/MainActivity;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method private open(Ljava/lang/String;)V
    .locals 2

    .line 400
    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.VIEW"

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    invoke-direct {v0, v1, p1}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, v0}, Lio/polyvpn/MainActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method private pinnedContext()Ljavax/net/ssl/SSLContext;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 339
    const-string v0, "X.509"

    invoke-static {v0}, Ljava/security/cert/CertificateFactory;->getInstance(Ljava/lang/String;)Ljava/security/cert/CertificateFactory;

    move-result-object v0

    .line 340
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v1

    const-string v2, "server.pem"

    invoke-virtual {v1, v2}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v1

    .line 341
    invoke-virtual {v0, v1}, Ljava/security/cert/CertificateFactory;->generateCertificate(Ljava/io/InputStream;)Ljava/security/cert/Certificate;

    move-result-object v0

    check-cast v0, Ljava/security/cert/X509Certificate;

    iput-object v0, p0, Lio/polyvpn/MainActivity;->pin:Ljava/security/cert/X509Certificate;

    .line 342
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 343
    invoke-static {}, Ljavax/net/ssl/TrustManagerFactory;->getDefaultAlgorithm()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljavax/net/ssl/TrustManagerFactory;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/TrustManagerFactory;

    move-result-object v0

    const/4 v1, 0x0

    .line 344
    move-object v2, v1

    check-cast v2, Ljava/security/KeyStore;

    invoke-virtual {v0, v1}, Ljavax/net/ssl/TrustManagerFactory;->init(Ljava/security/KeyStore;)V

    .line 346
    invoke-virtual {v0}, Ljavax/net/ssl/TrustManagerFactory;->getTrustManagers()[Ljavax/net/ssl/TrustManager;

    move-result-object v0

    array-length v2, v0

    const/4 v3, 0x0

    move-object v5, v1

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v2, :cond_1

    aget-object v6, v0, v4

    .line 347
    instance-of v7, v6, Ljavax/net/ssl/X509TrustManager;

    if-eqz v7, :cond_0

    move-object v5, v6

    check-cast v5, Ljavax/net/ssl/X509TrustManager;

    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 350
    :cond_1
    iget-object v0, p0, Lio/polyvpn/MainActivity;->pin:Ljava/security/cert/X509Certificate;

    .line 351
    new-instance v2, Lio/polyvpn/MainActivity$8;

    invoke-direct {v2, p0, v0, v5}, Lio/polyvpn/MainActivity$8;-><init>(Lio/polyvpn/MainActivity;Ljava/security/cert/X509Certificate;Ljavax/net/ssl/X509TrustManager;)V

    .line 368
    const-string v0, "TLS"

    invoke-static {v0}, Ljavax/net/ssl/SSLContext;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/SSLContext;

    move-result-object v0

    const/4 v4, 0x1

    .line 369
    new-array v4, v4, [Ljavax/net/ssl/TrustManager;

    aput-object v2, v4, v3

    invoke-virtual {v0, v1, v4, v1}, Ljavax/net/ssl/SSLContext;->init([Ljavax/net/ssl/KeyManager;[Ljavax/net/ssl/TrustManager;Ljava/security/SecureRandom;)V

    return-object v0
.end method

.method private static readAll(Ljava/io/InputStream;)[B
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 388
    :try_start_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x4000

    .line 389
    new-array v1, v1, [B

    .line 391
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    if-lez v2, :cond_0

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 392
    :cond_0
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 394
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    return-object v0

    :catchall_0
    move-exception v0

    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    .line 395
    goto :goto_2

    :goto_1
    throw v0

    :goto_2
    goto :goto_1
.end method

.method private readAsset(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 315
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object p1

    .line 316
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x2000

    .line 317
    new-array v1, v1, [B

    .line 319
    :goto_0
    invoke-virtual {p1, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    if-lez v2, :cond_0

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 320
    :cond_0
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V

    .line 321
    const-string p1, "UTF-8"

    invoke-virtual {v0, p1}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private respond(Ljava/lang/String;ILjava/lang/String;)V
    .locals 2

    .line 406
    iget-object v0, p0, Lio/polyvpn/MainActivity;->ui:Landroid/os/Handler;

    new-instance v1, Lio/polyvpn/MainActivity$9;

    invoke-direct {v1, p0, p1, p2, p3}, Lio/polyvpn/MainActivity$9;-><init>(Lio/polyvpn/MainActivity;Ljava/lang/String;ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method private startVpn()V
    .locals 3

    .line 202
    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lio/polyvpn/VpnSvc;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 203
    const-string v1, "connect"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 204
    const-string v1, "config"

    iget-object v2, p0, Lio/polyvpn/MainActivity;->pendingConfig:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 205
    const-string v1, "name"

    iget-object v2, p0, Lio/polyvpn/MainActivity;->pendingName:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 206
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1a

    if-lt v1, v2, :cond_0

    invoke-virtual {p0, v0}, Lio/polyvpn/MainActivity;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;

    goto :goto_0

    .line 207
    :cond_0
    invoke-virtual {p0, v0}, Lio/polyvpn/MainActivity;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;

    .line 208
    :goto_0
    const-string v0, "service started"

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    move-exception v0

    .line 210
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "start service: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 211
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "error:"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/MainActivity;->emit(Ljava/lang/String;)V

    return-void
.end method

.method static tcp(Ljava/lang/String;II)J
    .locals 4

    .line 268
    new-instance v0, Ljava/net/Socket;

    invoke-direct {v0}, Ljava/net/Socket;-><init>()V

    .line 269
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v1

    .line 271
    :try_start_0
    invoke-static {v0, p0, p1, p2}, Lio/polyvpn/NetworkPolicy;->connectSocket(Ljava/net/Socket;Ljava/lang/String;II)V

    .line 272
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide p0

    sub-long/2addr p0, v1

    const-wide/32 v1, 0xf4240

    div-long/2addr p0, v1

    const-wide/16 v1, 0x1

    invoke-static {v1, v2, p0, p1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 277
    :try_start_1
    invoke-virtual {v0}, Ljava/net/Socket;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    return-wide p0

    :catchall_1
    :try_start_2
    invoke-virtual {v0}, Ljava/net/Socket;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :catchall_2
    const-wide/16 p0, -0x1

    return-wide p0
.end method


# virtual methods
.method bridgeDevice()Ljava/lang/String;
    .locals 8

    const-string v0, "NFVPN:"

    const/4 v1, 0x0

    .line 289
    :try_start_0
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v2

    const-string v3, "android_id"

    invoke-static {v2, v3}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_1

    .line 290
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    const/16 v4, 0x8

    if-lt v3, v4, :cond_1

    const-string v3, "9774d56d682e549c"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_1

    const-string v3, "0+"

    invoke-virtual {v2, v3}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_1

    .line 291
    const-string v3, "SHA-256"

    invoke-static {v3}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v3

    .line 292
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v2, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, ":"

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getPackageName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v2, "UTF-8"

    invoke-virtual {v0, v2}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object v0

    .line 293
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "h"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/4 v3, 0x0

    :goto_0
    const/16 v4, 0x14

    if-ge v3, v4, :cond_0

    .line 294
    sget-object v4, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    const-string v5, "%02x"

    aget-byte v6, v0, v3

    and-int/lit16 v6, v6, 0xff

    invoke-static {v6}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    const/4 v7, 0x1

    new-array v7, v7, [Ljava/lang/Object;

    aput-object v6, v7, v1

    invoke-static {v4, v5, v7}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 295
    :cond_0
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v0

    :catchall_0
    move-exception v0

    .line 298
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "device id: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 300
    :cond_1
    const-string v0, "app"

    invoke-virtual {p0, v0, v1}, Lio/polyvpn/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const/4 v1, 0x0

    .line 301
    const-string v2, "device_h"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_2

    .line 303
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "hr"

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v3

    invoke-virtual {v3}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "-"

    const-string v5, ""

    invoke-virtual {v3, v4, v5}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 304
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    :cond_2
    return-object v1
.end method

.method declared-synchronized initCore()V
    .locals 2

    monitor-enter p0

    .line 261
    :try_start_0
    sget-boolean v0, Lio/polyvpn/MainActivity;->coreReady:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v0, :cond_0

    monitor-exit p0

    return-void

    .line 262
    :cond_0
    :try_start_1
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lgo/Seq;->setContext(Landroid/content/Context;)V

    .line 263
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    const-string v1, ""

    invoke-static {v0, v1}, Llibv2ray/Libv2ray;->initCoreEnv(Ljava/lang/String;Ljava/lang/String;)V

    const/4 v0, 0x1

    .line 264
    sput-boolean v0, Lio/polyvpn/MainActivity;->coreReady:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 265
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    :try_start_2
    monitor-exit p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw v0
.end method

.method legacyDevice()Ljava/lang/String;
    .locals 3

    .line 311
    const-string v0, "app"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lio/polyvpn/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "device"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 2

    const/16 v0, 0x4d

    const/4 v1, -0x1

    if-ne p1, v0, :cond_2

    .line 186
    iget-object p1, p0, Lio/polyvpn/MainActivity;->pickCb:Landroid/webkit/ValueCallback;

    const/4 v0, 0x0

    .line 187
    iput-object v0, p0, Lio/polyvpn/MainActivity;->pickCb:Landroid/webkit/ValueCallback;

    if-eqz p1, :cond_1

    if-ne p2, v1, :cond_0

    if-eqz p3, :cond_0

    .line 188
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    if-eqz p2, :cond_0

    const/4 p2, 0x1

    new-array v0, p2, [Landroid/net/Uri;

    const/4 p2, 0x0

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p3

    aput-object p3, v0, p2

    :cond_0
    invoke-interface {p1, v0}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    :cond_1
    return-void

    :cond_2
    const/16 v0, 0x7d1

    if-ne p1, v0, :cond_5

    .line 192
    const-string p1, "denied"

    if-ne p2, v1, :cond_3

    const-string p3, "granted"

    goto :goto_0

    :cond_3
    move-object p3, p1

    :goto_0
    const-string v0, "VPN permission "

    invoke-virtual {v0, p3}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    if-ne p2, v1, :cond_4

    .line 193
    invoke-direct {p0}, Lio/polyvpn/MainActivity;->startVpn()V

    return-void

    .line 194
    :cond_4
    invoke-static {p1}, Lio/polyvpn/MainActivity;->emit(Ljava/lang/String;)V

    return-void

    .line 197
    :cond_5
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    return-void
.end method

.method public onBackPressed()V
    .locals 3

    .line 154
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    const-string v1, "(window.__back && window.__back()) ? \'1\' : \'0\'"

    new-instance v2, Lio/polyvpn/MainActivity$4;

    invoke-direct {v2, p0}, Lio/polyvpn/MainActivity$4;-><init>(Lio/polyvpn/MainActivity;)V

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    const/4 v0, 0x1

    .line 161
    invoke-virtual {p0, v0}, Lio/polyvpn/MainActivity;->moveTaskToBack(Z)Z

    return-void
.end method

.method protected onNewIntent(Landroid/content/Intent;)V
    .locals 1

    invoke-super {p0, p1}, Landroid/app/Activity;->onNewIntent(Landroid/content/Intent;)V

    invoke-virtual {p0, p1}, Lio/polyvpn/MainActivity;->setIntent(Landroid/content/Intent;)V

    invoke-static {p0, p1}, Lio/polyvpn/MozillaAuthManager;->handleRedirect(Landroid/app/Activity;Landroid/content/Intent;)V

    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    if-eqz v0, :new_intent_done

    invoke-virtual {v0}, Landroid/webkit/WebView;->reload()V

    :new_intent_done
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 4

    const-string v0, "https://"

    .line 60
    invoke-static {p0}, Lio/polyvpn/CrashGuard;->install(Landroid/content/Context;)V

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    .line 61
    sput-object p0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    .line 62
    invoke-static {p0}, Lio/polyvpn/NotifyJob;->schedule(Landroid/content/Context;)V

    .line 63
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x21

    const/4 v2, 0x1

    if-lt p1, v1, :cond_0

    const-string p1, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {p0, p1}, Lio/polyvpn/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_0

    .line 65
    :try_start_0
    new-array v1, v2, [Ljava/lang/String;

    const/4 v3, 0x0

    aput-object p1, v1, v3

    const/4 p1, 0x7

    invoke-virtual {p0, v1, p1}, Lio/polyvpn/MainActivity;->requestPermissions([Ljava/lang/String;I)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    nop

    .line 69
    :cond_0
    :goto_0
    new-instance p1, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/MainActivity$1;

    invoke-direct {v1, p0}, Lio/polyvpn/MainActivity$1;-><init>(Lio/polyvpn/MainActivity;)V

    invoke-direct {p1, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 78
    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    .line 79
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x15

    if-lt p1, v1, :cond_1

    .line 80
    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    .line 81
    const-string v1, "#303F9F"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {p1, v3}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 82
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p1, v1}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 85
    :cond_1
    :try_start_1
    const-string p1, "config.json"

    invoke-direct {p0, p1}, Lio/polyvpn/MainActivity;->readAsset(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lio/polyvpn/MainActivity;->configJson:Ljava/lang/String;

    .line 86
    new-instance p1, Lorg/json/JSONObject;

    iget-object v1, p0, Lio/polyvpn/MainActivity;->configJson:Ljava/lang/String;

    invoke-direct {p1, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 87
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v0, "host"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, ":"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "port"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lio/polyvpn/MainActivity;->base:Ljava/lang/String;

    .line 88
    invoke-direct {p0}, Lio/polyvpn/MainActivity;->pinnedContext()Ljavax/net/ssl/SSLContext;

    move-result-object p1

    iput-object p1, p0, Lio/polyvpn/MainActivity;->pinned:Ljavax/net/ssl/SSLContext;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 91
    :catch_0
    new-instance p1, Landroid/webkit/WebView;

    invoke-direct {p1, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    .line 92
    const-string v0, "#0b1020"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 93
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object p1

    .line 94
    invoke-virtual {p1, v2}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 95
    invoke-virtual {p1, v2}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    const/16 v0, 0x64

    .line 96
    invoke-virtual {p1, v0}, Landroid/webkit/WebSettings;->setTextZoom(I)V

    .line 97
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    const/4 v0, 0x2

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->setOverScrollMode(I)V

    .line 98
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    new-instance v0, Lio/polyvpn/MainActivity$Bridge;

    const/4 v1, 0x0

    invoke-direct {v0, p0, v1}, Lio/polyvpn/MainActivity$Bridge;-><init>(Lio/polyvpn/MainActivity;Lio/polyvpn/MainActivity$1;)V

    const-string v1, "AppBridge"

    invoke-virtual {p1, v0, v1}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    .line 99
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    new-instance v0, Lio/polyvpn/MainActivity$2;

    invoke-direct {v0, p0}, Lio/polyvpn/MainActivity$2;-><init>(Lio/polyvpn/MainActivity;)V

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    .line 116
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    new-instance v0, Lio/polyvpn/MainActivity$3;

    invoke-direct {v0, p0}, Lio/polyvpn/MainActivity$3;-><init>(Lio/polyvpn/MainActivity;)V

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 124
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p0, p1}, Lio/polyvpn/MainActivity;->setContentView(Landroid/view/View;)V

    .line 125
    iget-object p1, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    const-string v0, "file:///android_asset/index.html"

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    invoke-virtual {p0}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    move-result-object v1

    invoke-static {p0, v1}, Lio/polyvpn/MozillaAuthManager;->handleRedirect(Landroid/app/Activity;Landroid/content/Intent;)V

    return-void
.end method

.method protected onDestroy()V
    .locals 1

    .line 167
    sget-object v0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    if-ne v0, p0, :cond_0

    const/4 v0, 0x0

    sput-object v0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    .line 168
    :cond_0
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method protected onPause()V
    .locals 1

    .line 143
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->onPause()V

    .line 144
    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->pauseTimers()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 147
    :catchall_0
    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    return-void
.end method

.method protected onResume()V
    .locals 1

    .line 130
    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    .line 131
    sput-object p0, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    .line 133
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->onResume()V

    .line 134
    iget-object v0, p0, Lio/polyvpn/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->resumeTimers()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 137
    :catchall_0
    sget-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->emit(Ljava/lang/String;)V

    return-void
.end method

.method openConn(Ljava/lang/String;)Ljavax/net/ssl/HttpsURLConnection;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    const-string v1, "http"

    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    goto/16 :goto_0

    .line 216
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v1, p0, Lio/polyvpn/MainActivity;->base:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    :goto_0
    invoke-static {}, Lio/polyvpn/NetworkPolicy;->requiresTunnel()Z

    move-result v0

    invoke-virtual {p0, p1, v0}, Lio/polyvpn/MainActivity;->openUrl(Ljava/lang/String;Z)Ljavax/net/ssl/HttpsURLConnection;

    move-result-object p1

    return-object p1
.end method

.method openUrl(Ljava/lang/String;Z)Ljavax/net/ssl/HttpsURLConnection;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 221
    invoke-static {}, Lio/polyvpn/NetworkPolicy;->requiresTunnel()Z

    move-result v0

    if-eqz v0, :tunnel_policy_done

    const/4 p2, 0x1

    :tunnel_policy_done
    iget-object v0, p0, Lio/polyvpn/MainActivity;->pinned:Ljavax/net/ssl/SSLContext;

    if-eqz v0, :cond_1

    .line 222
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    if-eqz p2, :cond_0

    .line 224
    new-instance p1, Ljava/net/Proxy;

    sget-object p2, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v1, Ljava/net/InetSocketAddress;

    const-string v2, "127.0.0.1"

    const/16 v3, 0x2a39

    invoke-direct {v1, v2, v3}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {p1, p2, v1}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    invoke-virtual {v0, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_0

    .line 225
    :cond_0
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_0
    check-cast p1, Ljavax/net/ssl/HttpsURLConnection;

    .line 226
    iget-object p2, p0, Lio/polyvpn/MainActivity;->pinned:Ljavax/net/ssl/SSLContext;

    invoke-virtual {p2}, Ljavax/net/ssl/SSLContext;->getSocketFactory()Ljavax/net/ssl/SSLSocketFactory;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setSSLSocketFactory(Ljavax/net/ssl/SSLSocketFactory;)V

    .line 227
    new-instance p2, Lio/polyvpn/MainActivity$6;

    invoke-direct {p2, p0}, Lio/polyvpn/MainActivity$6;-><init>(Lio/polyvpn/MainActivity;)V

    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setHostnameVerifier(Ljavax/net/ssl/HostnameVerifier;)V

    const/16 p2, 0x3a98

    .line 238
    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setConnectTimeout(I)V

    const/16 p2, 0x7530

    .line 239
    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setReadTimeout(I)V

    .line 240
    const-string p2, "X-Device"

    invoke-virtual {p0}, Lio/polyvpn/MainActivity;->bridgeDevice()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, p2, v0}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 241
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "Mozilla/5.0 (Linux; Android "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v0, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, ") AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36 NUFiLTER"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v0, "User-Agent"

    invoke-virtual {p1, v0, p2}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const/4 p2, 0x0

    .line 242
    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setUseCaches(Z)V

    return-object p1

    .line 221
    :cond_1
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "config"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method
