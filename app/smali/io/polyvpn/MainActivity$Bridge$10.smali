.class Lio/polyvpn/MainActivity$Bridge$10;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->fetchSub(Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 716
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$10;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$10;->val$url:Ljava/lang/String;

    iput-object p3, p0, Lio/polyvpn/MainActivity$Bridge$10;->val$id:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 17

    move-object/from16 v1, p0

    .line 719
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 721
    sget-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const/4 v3, 0x1

    if-eqz v0, :cond_0

    sget-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v5, "connected"

    invoke-virtual {v0, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v5, 0x1

    goto :goto_0

    :cond_0
    const/4 v5, 0x0

    .line 722
    :goto_0
    const-string v6, ""

    move-object v0, v6

    const/4 v7, 0x0

    :goto_1
    const/4 v8, 0x2

    const-string v9, "via"

    const-string v10, "code"

    if-ge v7, v8, :cond_f

    # route: connected -> attempt 0 through the tunnel (127.0.0.1:10809), attempt 1 direct;
    # not connected -> direct. The loop runs twice (v7 = 0, 1), so the direct fallback must be
    # attempt 1. The app is excluded from its own VPN, so "direct" never uses the tunnel and
    # must not be the first choice while connected.
    if-eqz v5, :cond_11

    if-eqz v7, :goto_d

    :cond_11
    const/4 v8, 0x0

    goto :goto_2

    :goto_d
    const/4 v8, 0x1

    :goto_2
    if-eqz v8, :cond_2

    if-nez v5, :cond_2

    goto/16 :goto_c

    .line 727
    :cond_2
    :try_start_0
    new-instance v12, Ljava/net/URL;

    iget-object v13, v1, Lio/polyvpn/MainActivity$Bridge$10;->val$url:Ljava/lang/String;

    invoke-direct {v12, v13}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    if-eqz v8, :cond_3

    .line 729
    new-instance v13, Ljava/net/Proxy;

    sget-object v14, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v15, Ljava/net/InetSocketAddress;

    const-string v11, "127.0.0.1"

    const/16 v4, 0x2a39

    invoke-direct {v15, v11, v4}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v13, v14, v15}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    invoke-virtual {v12, v13}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v4

    goto :goto_3

    .line 730
    :cond_3
    invoke-virtual {v12}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v4

    :goto_3
    check-cast v4, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 731
    :try_start_1
    instance-of v11, v4, Ljavax/net/ssl/HttpsURLConnection;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    if-eqz v11, :cond_4

    .line 732
    :try_start_2
    move-object v11, v4

    check-cast v11, Ljavax/net/ssl/HttpsURLConnection;

    iget-object v12, v1, Lio/polyvpn/MainActivity$Bridge$10;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v12, v12, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v12}, Lio/polyvpn/NotifyJob;->ssl(Landroid/content/Context;)Ljavax/net/ssl/SSLContext;

    move-result-object v12

    invoke-virtual {v12}, Ljavax/net/ssl/SSLContext;->getSocketFactory()Ljavax/net/ssl/SSLSocketFactory;

    move-result-object v12

    invoke-virtual {v11, v12}, Ljavax/net/ssl/HttpsURLConnection;->setSSLSocketFactory(Ljavax/net/ssl/SSLSocketFactory;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_4

    :catchall_0
    move-exception v0

    move-object v11, v4

    move/from16 v16, v5

    goto/16 :goto_a

    :cond_4
    :goto_4
    const/16 v11, 0x1f40

    .line 733
    :try_start_3
    invoke-virtual {v4, v11}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v11, 0x4e20

    .line 734
    invoke-virtual {v4, v11}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 735
    invoke-virtual {v4, v3}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 736
    const-string v11, "User-Agent"

    const-string v12, "v2rayNG/1.8.5"

    invoke-virtual {v4, v11, v12}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 737
    const-string v11, "Accept"

    const-string v12, "*/*"

    invoke-virtual {v4, v11, v12}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 738
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v11
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    const/16 v12, 0x190

    if-ge v11, v12, :cond_5

    .line 739
    :try_start_4
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v13
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    goto :goto_5

    :cond_5
    :try_start_5
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v13

    .line 740
    :goto_5
    new-instance v14, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v14}, Ljava/io/ByteArrayOutputStream;-><init>()V

    if-eqz v13, :cond_8

    const/16 v15, 0x4000

    .line 742
    new-array v15, v15, [B

    .line 744
    :goto_6
    invoke-virtual {v13, v15}, Ljava/io/InputStream;->read([B)I

    move-result v3

    if-lez v3, :cond_6

    invoke-virtual {v14}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v12
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    move/from16 v16, v5

    const/high16 v5, 0x400000

    if-ge v12, v5, :cond_7

    const/4 v5, 0x0

    :try_start_6
    invoke-virtual {v14, v15, v5, v3}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    move/from16 v5, v16

    const/16 v12, 0x190

    goto :goto_6

    :cond_6
    move/from16 v16, v5

    .line 745
    :cond_7
    invoke-virtual {v13}, Ljava/io/InputStream;->close()V

    goto :goto_7

    :cond_8
    move/from16 v16, v5

    .line 747
    :goto_7
    invoke-virtual {v2, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 748
    const-string v3, "body"

    new-instance v5, Ljava/lang/String;

    invoke-virtual {v14}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v12

    const-string v13, "UTF-8"

    invoke-direct {v5, v12, v13}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    invoke-virtual {v2, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 749
    const-string v3, "subscription-userinfo"

    invoke-virtual {v4, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 750
    const-string v5, "info"

    if-nez v3, :cond_9

    move-object v3, v6

    :cond_9
    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 751
    const-string v3, "profile-title"

    invoke-virtual {v4, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 752
    const-string v5, "title"

    if-nez v3, :cond_a

    move-object v3, v6

    :cond_a
    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz v8, :cond_b

    .line 753
    const-string v3, "vpn"

    goto :goto_8

    :cond_b
    const-string v3, "direct"

    :goto_8
    invoke-virtual {v2, v9, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    const/16 v3, 0x190

    if-ge v11, v3, :cond_c

    if-eqz v4, :cond_f

    .line 758
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    goto :goto_c

    :cond_c
    if-eqz v4, :cond_d

    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->disconnect()V

    goto :goto_b

    :catchall_1
    move-exception v0

    goto :goto_9

    :catchall_2
    move-exception v0

    move/from16 v16, v5

    :goto_9
    move-object v11, v4

    goto :goto_a

    :catchall_3
    move-exception v0

    move/from16 v16, v5

    const/4 v11, 0x0

    .line 756
    :goto_a
    :try_start_7
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, ": "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    if-eqz v11, :cond_d

    .line 758
    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_d
    :goto_b
    add-int/lit8 v7, v7, 0x1

    move/from16 v5, v16

    const/4 v3, 0x1

    goto/16 :goto_1

    :catchall_4
    move-exception v0

    if-eqz v11, :cond_e

    invoke-virtual {v11}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 759
    :cond_e
    throw v0

    .line 762
    :cond_f
    :goto_c
    :try_start_8
    invoke-virtual {v2, v10}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_10

    const/4 v5, 0x0

    invoke-virtual {v2, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 763
    :cond_10
    const-string v3, "err"

    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_5

    .line 766
    :catchall_5
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "sub fetch: "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v10}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 767
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "window.__subres && window.__subres("

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v3, v1, Lio/polyvpn/MainActivity$Bridge$10;->val$id:Ljava/lang/String;

    invoke-static {v3}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, ","

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, ")"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/MainActivity;->js(Ljava/lang/String;)V

    return-void
.end method
