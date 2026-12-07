.class Lio/polyvpn/MainActivity$Bridge$6;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$body:Ljava/lang/String;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$method:Ljava/lang/String;

.field final synthetic val$path:Ljava/lang/String;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 588
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$6;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$path:Ljava/lang/String;

    iput-object p3, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$method:Ljava/lang/String;

    iput-object p4, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$body:Ljava/lang/String;

    iput-object p5, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$id:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 593
    :try_start_0
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v2, v2, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v3, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$path:Ljava/lang/String;

    invoke-virtual {v2, v3}, Lio/polyvpn/MainActivity;->openConn(Ljava/lang/String;)Ljavax/net/ssl/HttpsURLConnection;

    move-result-object v1

    .line 594
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$method:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljavax/net/ssl/HttpsURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 5951
    const-string v2, "User-Agent"

    const-string v3, "Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

    invoke-virtual {v1, v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 595
    const-string v2, "Content-Type"

    const-string v3, "application/json; charset=utf-8"

    invoke-virtual {v1, v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 596
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$body:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v3, "UTF-8"

    if-eqz v2, :cond_0

    :try_start_1
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_0

    .line 597
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$body:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v2

    const/4 v4, 0x1

    .line 598
    invoke-virtual {v1, v4}, Ljavax/net/ssl/HttpsURLConnection;->setDoOutput(Z)V

    .line 599
    array-length v4, v2

    invoke-virtual {v1, v4}, Ljavax/net/ssl/HttpsURLConnection;->setFixedLengthStreamingMode(I)V

    .line 600
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v4

    .line 601
    invoke-virtual {v4, v2}, Ljava/io/OutputStream;->write([B)V

    .line 602
    invoke-virtual {v4}, Ljava/io/OutputStream;->close()V

    .line 604
    :cond_0
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result v2

    const/16 v4, 0x190

    if-lt v2, v4, :cond_1

    .line 605
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v4

    goto :goto_0

    :cond_1
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v4

    .line 606
    :goto_0
    const-string v5, "{}"

    if-eqz v4, :cond_3

    .line 608
    new-instance v5, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v5}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v6, 0x2000

    .line 609
    new-array v6, v6, [B

    .line 611
    :goto_1
    invoke-virtual {v4, v6}, Ljava/io/InputStream;->read([B)I

    move-result v7

    if-lez v7, :cond_2

    invoke-virtual {v5, v6, v0, v7}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 612
    :cond_2
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V

    .line 613
    invoke-virtual {v5, v3}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 615
    :cond_3
    iget-object v3, p0, Lio/polyvpn/MainActivity$Bridge$6;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v3, v3, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v4, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$id:Ljava/lang/String;

    invoke-static {v3, v4, v2, v5}, Lio/polyvpn/MainActivity;->access$1000(Lio/polyvpn/MainActivity;Ljava/lang/String;ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v1, :cond_4

    .line 627
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    return-void

    :catchall_0
    move-exception v2

    .line 617
    :try_start_2
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "request "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v4, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$path:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, " failed: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 619
    :try_start_3
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    .line 620
    const-string v4, "error"

    const-string v5, "\u0627\u0631\u062a\u0628\u0627\u0637 \u0628\u0627 \u0633\u0631\u0648\u0631 \u0628\u0631\u0642\u0631\u0627\u0631 \u0646\u0634\u062f"

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 621
    const-string v4, "detail"

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 622
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v2, v2, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v4, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$id:Ljava/lang/String;

    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v4, v0, v3}, Lio/polyvpn/MainActivity;->access$1000(Lio/polyvpn/MainActivity;Ljava/lang/String;ILjava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    .line 624
    :catchall_1
    :try_start_4
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$6;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v2, v2, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v3, p0, Lio/polyvpn/MainActivity$Bridge$6;->val$id:Ljava/lang/String;

    const-string v4, "{\"error\":\"\u0627\u0631\u062a\u0628\u0627\u0637 \u0628\u0627 \u0633\u0631\u0648\u0631 \u0628\u0631\u0642\u0631\u0627\u0631 \u0646\u0634\u062f\"}"

    invoke-static {v2, v3, v0, v4}, Lio/polyvpn/MainActivity;->access$1000(Lio/polyvpn/MainActivity;Ljava/lang/String;ILjava/lang/String;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :goto_2
    if-eqz v1, :cond_4

    .line 627
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    :cond_4
    return-void

    :catchall_2
    move-exception v0

    if-eqz v1, :cond_5

    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 628
    :cond_5
    goto :goto_4

    :goto_3
    throw v0

    :goto_4
    goto :goto_3
.end method
