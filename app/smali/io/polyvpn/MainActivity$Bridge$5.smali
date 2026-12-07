.class Lio/polyvpn/MainActivity$Bridge$5;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->loadImg(Ljava/lang/String;Ljava/lang/String;)V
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

    .line 543
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$url:Ljava/lang/String;

    iput-object p3, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$id:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 10

    .line 548
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$600(Lio/polyvpn/MainActivity;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_8

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$url:Ljava/lang/String;

    if-eqz v0, :cond_8

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v2, v2, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v2}, Lio/polyvpn/MainActivity;->access$600(Lio/polyvpn/MainActivity;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_8

    .line 549
    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v1}, Lio/polyvpn/MainActivity;->getCacheDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "img"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 550
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    :cond_0
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "cache dir"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 551
    :cond_1
    :goto_0
    const-string v1, "SHA-1"

    invoke-static {v1}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v1

    .line 552
    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$url:Ljava/lang/String;

    const-string v3, "UTF-8"

    invoke-virtual {v2, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object v1

    .line 553
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    .line 554
    array-length v3, v1

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_1
    const/4 v6, 0x1

    if-ge v5, v3, :cond_2

    aget-byte v7, v1, v5

    sget-object v8, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    const-string v9, "%02x"

    and-int/lit16 v7, v7, 0xff

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    new-array v6, v6, [Ljava/lang/Object;

    aput-object v7, v6, v4

    invoke-static {v8, v9, v6}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    .line 555
    :cond_2
    new-instance v1, Ljava/io/File;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 557
    invoke-virtual {v1}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_3

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v2

    const-wide/16 v7, 0x0

    cmp-long v0, v2, v7

    if-lez v0, :cond_3

    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, v1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$800(Ljava/io/InputStream;)[B

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_2

    :cond_3
    const/4 v0, 0x0

    :goto_2
    if-nez v0, :cond_5

    .line 560
    :try_start_1
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$url:Ljava/lang/String;

    invoke-static {v0, v2, v4}, Lio/polyvpn/MainActivity;->access$900(Lio/polyvpn/MainActivity;Ljava/lang/String;Z)[B

    move-result-object v0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_3

    :catch_0
    move-exception v0

    .line 562
    :try_start_2
    sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v3, "connected"

    invoke-virtual {v2, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_4

    .line 563
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge$5;->val$url:Ljava/lang/String;

    invoke-static {v0, v2, v6}, Lio/polyvpn/MainActivity;->access$900(Lio/polyvpn/MainActivity;Ljava/lang/String;Z)[B

    move-result-object v0

    .line 565
    :goto_3
    new-instance v2, Ljava/io/FileOutputStream;

    invoke-direct {v2, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    .line 566
    invoke-virtual {v2, v0}, Ljava/io/FileOutputStream;->write([B)V

    .line 567
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V

    goto :goto_4

    .line 562
    :cond_4
    throw v0

    .line 569
    :cond_5
    :goto_4
    array-length v1, v0

    const/4 v2, 0x3

    if-le v1, v2, :cond_6

    aget-byte v1, v0, v4

    const/16 v2, -0x77

    if-ne v1, v2, :cond_6

    const-string v1, "image/png"

    goto :goto_5

    .line 570
    :cond_6
    array-length v1, v0

    const/16 v2, 0xc

    if-le v1, v2, :cond_7

    const/16 v1, 0x8

    aget-byte v1, v0, v1

    const/16 v2, 0x57

    if-ne v1, v2, :cond_7

    const/16 v1, 0x9

    aget-byte v1, v0, v1

    const/16 v2, 0x45

    if-ne v1, v2, :cond_7

    const-string v1, "image/webp"

    goto :goto_5

    :cond_7
    const-string v1, "image/jpeg"

    .line 571
    :goto_5
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "data:"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ";base64,"

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v1, 0x2

    invoke-static {v0, v1}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_6

    .line 548
    :cond_8
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "not our server"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :catchall_0
    move-exception v0

    .line 573
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "image: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    const-string v0, ""

    .line 576
    :goto_6
    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$5;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v1}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v1

    new-instance v2, Lio/polyvpn/MainActivity$Bridge$5$1;

    invoke-direct {v2, p0, v0}, Lio/polyvpn/MainActivity$Bridge$5$1;-><init>(Lio/polyvpn/MainActivity$Bridge$5;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
