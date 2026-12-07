.class Lio/polyvpn/MainActivity$Bridge;
.super Ljava/lang/Object;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lio/polyvpn/MainActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x2
    name = "Bridge"
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/MainActivity;


# direct methods
.method private constructor <init>(Lio/polyvpn/MainActivity;)V
    .locals 0

    .line 414
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lio/polyvpn/MainActivity;Lio/polyvpn/MainActivity$1;)V
    .locals 0

    .line 414
    invoke-direct {p0, p1}, Lio/polyvpn/MainActivity$Bridge;-><init>(Lio/polyvpn/MainActivity;)V

    return-void
.end method


# virtual methods
.method public connect(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 635
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$7;

    invoke-direct {v1, p0, p1, p2}, Lio/polyvpn/MainActivity$Bridge$7;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public copy(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 678
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-string v1, "clipboard"

    invoke-virtual {v0, v1}, Lio/polyvpn/MainActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/ClipboardManager;

    if-eqz v0, :cond_0

    .line 679
    const-string v1, "text"

    invoke-static {v1, p1}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V

    :cond_0
    return-void
.end method

.method public disconnect()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 656
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$8;

    invoke-direct {v1, p0}, Lio/polyvpn/MainActivity$Bridge$8;-><init>(Lio/polyvpn/MainActivity$Bridge;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public fetchSub(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 716
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$10;

    invoke-direct {v1, p0, p2, p1}, Lio/polyvpn/MainActivity$Bridge$10;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 769
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public getBypass()Ljava/lang/String;
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 690
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-string v1, "app"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lio/polyvpn/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "bypass"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public getClip()Ljava/lang/String;
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 702
    const-string v0, ""

    :try_start_0
    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-string v2, "clipboard"

    invoke-virtual {v1, v2}, Lio/polyvpn/MainActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/content/ClipboardManager;

    if-eqz v1, :cond_1

    .line 703
    invoke-virtual {v1}, Landroid/content/ClipboardManager;->hasPrimaryClip()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-virtual {v1}, Landroid/content/ClipboardManager;->getPrimaryClip()Landroid/content/ClipData;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/ClipData;->getItemCount()I

    move-result v2

    if-lez v2, :cond_1

    .line 704
    invoke-virtual {v1}, Landroid/content/ClipboardManager;->getPrimaryClip()Landroid/content/ClipData;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/content/ClipData;->getItemAt(I)Landroid/content/ClipData$Item;

    move-result-object v1

    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v1, v2}, Landroid/content/ClipData$Item;->coerceToText(Landroid/content/Context;)Ljava/lang/CharSequence;

    move-result-object v1

    if-nez v1, :cond_0

    return-object v0

    .line 705
    :cond_0
    invoke-interface {v1}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    return-object v0
.end method

.method public getConfig()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 417
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$500(Lio/polyvpn/MainActivity;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public getDevice()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 422
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v0}, Lio/polyvpn/MainActivity;->bridgeDevice()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public getIps()Ljava/lang/String;
    .locals 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 775
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 777
    :try_start_0
    invoke-static {}, Ljava/net/NetworkInterface;->getNetworkInterfaces()Ljava/util/Enumeration;

    move-result-object v1

    invoke-static {v1}, Ljava/util/Collections;->list(Ljava/util/Enumeration;)Ljava/util/ArrayList;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_0
    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_6

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/net/NetworkInterface;

    .line 778
    invoke-virtual {v2}, Ljava/net/NetworkInterface;->isUp()Z

    move-result v3

    if-eqz v3, :cond_0

    invoke-virtual {v2}, Ljava/net/NetworkInterface;->isLoopback()Z

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_0

    .line 779
    :cond_1
    invoke-virtual {v2}, Ljava/net/NetworkInterface;->getName()Ljava/lang/String;

    move-result-object v3

    .line 780
    const-string v4, "tun"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_0

    const-string v4, "rmnet"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_0

    const-string v4, "ccmni"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_0

    const-string v4, "xray"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_0

    const-string v4, "dummy"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_2

    goto :goto_0

    .line 781
    :cond_2
    invoke-virtual {v2}, Ljava/net/NetworkInterface;->getInetAddresses()Ljava/util/Enumeration;

    move-result-object v2

    invoke-static {v2}, Ljava/util/Collections;->list(Ljava/util/Enumeration;)Ljava/util/ArrayList;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_3
    :goto_1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_0

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/net/InetAddress;

    .line 782
    instance-of v5, v4, Ljava/net/Inet4Address;

    if-eqz v5, :cond_3

    invoke-virtual {v4}, Ljava/net/InetAddress;->isSiteLocalAddress()Z

    move-result v5

    if-nez v5, :cond_4

    goto :goto_1

    .line 783
    :cond_4
    invoke-virtual {v4}, Ljava/net/InetAddress;->getHostAddress()Ljava/lang/String;

    move-result-object v4

    .line 784
    const-string v5, "10.111.222."

    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_5

    goto :goto_1

    .line 785
    :cond_5
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    .line 786
    const-string v6, "if"

    invoke-virtual {v5, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 787
    const-string v6, "ip"

    invoke-virtual {v5, v6, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 788
    invoke-virtual {v0, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v1

    .line 792
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "ips: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 794
    :cond_6
    invoke-virtual {v0}, Lorg/json/JSONArray;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public getLegacyDevice()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 427
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v0}, Lio/polyvpn/MainActivity;->legacyDevice()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public getLog()Ljava/lang/String;
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 501
    sget-object v0, Lio/polyvpn/VpnSvc;->LOG:Ljava/lang/StringBuilder;

    monitor-enter v0

    .line 502
    :try_start_0
    sget-object v1, Lio/polyvpn/VpnSvc;->LOG:Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    monitor-exit v0

    return-object v1

    :catchall_0
    move-exception v1

    .line 503
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v1
.end method

.method public getSharedText()Ljava/lang/String;
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v0}, Lio/polyvpn/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object v1

    if-eqz v1, :no_shared_text

    const-string v0, "android.intent.extra.TEXT"

    invoke-virtual {v1, v0}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v0}, Landroid/content/Intent;->removeExtra(Ljava/lang/String;)V

    move-object v0, v2

    if-eqz v0, :no_shared_text

    return-object v0

    :no_shared_text
    const-string v0, ""

    return-object v0
.end method

.method public getState()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 535
    sget-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    return-object v0
.end method

.method public consumeTileToggle()Z
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-virtual {v0}, Lio/polyvpn/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    if-eqz v0, :not_tile

    invoke-virtual {v0}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object v1

    const-string v2, "io.repower.vpn.TILE_TOGGLE"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :not_tile

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    const/4 v0, 0x1

    return v0

    :not_tile
    const/4 v0, 0x0

    return v0
.end method

.method public getTraffic()Ljava/lang/String;
    .locals 8
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 432
    sget-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v1, "connected"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "0,0"

    return-object v0

    .line 433
    :cond_0
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v0

    .line 434
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v2, 0x0

    aget-wide v2, v0, v2

    sget-wide v4, Lio/polyvpn/VpnSvc;->rx0:J

    sub-long/2addr v2, v4

    const-wide/16 v4, 0x0

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v2, ","

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v2, 0x1

    aget-wide v2, v0, v2

    sget-wide v6, Lio/polyvpn/VpnSvc;->tx0:J

    sub-long/2addr v2, v6

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public listApps()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 800
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$11;

    invoke-direct {v1, p0}, Lio/polyvpn/MainActivity$Bridge$11;-><init>(Lio/polyvpn/MainActivity$Bridge;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 826
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public loadImg(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 543
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$5;

    invoke-direct {v1, p0, p2, p1}, Lio/polyvpn/MainActivity$Bridge$5;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 583
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public log(Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 508
    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    return-void
.end method

.method public openUrl(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 668
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$9;

    invoke-direct {v1, p0, p1}, Lio/polyvpn/MainActivity$Bridge$9;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public openBrowser(Ljava/lang/String;Z)V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0, p1, p2}, Lio/polyvpn/BrowserActivity;->launch(Landroid/app/Activity;Ljava/lang/String;Z)V

    return-void
.end method


.method public pingConfig(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V
    .locals 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 440
    sget-object v0, Lio/polyvpn/MainActivity;->POOL:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$1;

    move-object v2, p0

    move-object v4, p1

    move-object v3, p2

    move-object v5, p3

    move v6, p4

    invoke-direct/range {v1 .. v6}, Lio/polyvpn/MainActivity$Bridge$1;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    return-void
.end method

.method public request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 588
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$6;

    move-object v2, p0

    move-object v6, p1

    move-object v4, p2

    move-object v3, p3

    move-object v5, p4

    invoke-direct/range {v1 .. v6}, Lio/polyvpn/MainActivity$Bridge$6;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 630
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public setBars(Ljava/lang/String;Z)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 513
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$4;

    invoke-direct {v1, p0, p1, p2}, Lio/polyvpn/MainActivity$Bridge$4;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Z)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public setBypass(Ljava/lang/String;)V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 695
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-string v1, "app"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lio/polyvpn/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    if-nez p1, :cond_0

    const-string v1, ""

    goto :goto_0

    :cond_0
    move-object v1, p1

    :goto_0
    const-string v2, "bypass"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 696
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "bypass apps: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    return-void
.end method

.method public setLang(Ljava/lang/String;)V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 685
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const-string v1, "app"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lio/polyvpn/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    if-nez p1, :cond_0

    const-string p1, "fa"

    :cond_0
    const-string v1, "lang"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method public share(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 484
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$700(Lio/polyvpn/MainActivity;)Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$3;

    invoke-direct {v1, p0, p1}, Lio/polyvpn/MainActivity$Bridge$3;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public tcpPing(Ljava/lang/String;Ljava/lang/String;I)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 468
    sget-object v0, Lio/polyvpn/MainActivity;->POOL:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lio/polyvpn/MainActivity$Bridge$2;

    invoke-direct {v1, p0, p2, p3, p1}, Lio/polyvpn/MainActivity$Bridge$2;-><init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;ILjava/lang/String;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    return-void
.end method

.method public update(Ljava/lang/String;)V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 479
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    if-eqz p1, :cond_0

    const-string v1, "http"

    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    :cond_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v2, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v2}, Lio/polyvpn/MainActivity;->access$600(Lio/polyvpn/MainActivity;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez p1, :cond_1

    const-string p1, "/download"

    :cond_1
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_0
    invoke-static {v0, p1}, Lio/polyvpn/MainActivity;->access$200(Lio/polyvpn/MainActivity;Ljava/lang/String;)V

    return-void
.end method

.method public installUpdate()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;

    move-result-object v1

    invoke-static {v0, v1}, Lio/polyvpn/DeltaUpdateManager;->installPending(Landroid/app/Activity;Landroid/webkit/WebView;)V

    return-void
.end method
.method public checkUpdate()V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;

    move-result-object v1

    sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lio/polyvpn/DeltaUpdateManager;->start(Landroid/app/Activity;Landroid/webkit/WebView;Ljava/lang/String;)V

    return-void
.end method

.method public checkContentPack()V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;

    move-result-object v1

    sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lio/polyvpn/ContentPackManager;->check(Landroid/app/Activity;Landroid/webkit/WebView;Ljava/lang/String;)V

    return-void
.end method

.method public installContentPack()V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$300(Lio/polyvpn/MainActivity;)Landroid/webkit/WebView;

    move-result-object v1

    sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lio/polyvpn/ContentPackManager;->install(Landroid/app/Activity;Landroid/webkit/WebView;Ljava/lang/String;)V

    return-void
.end method

.method public activateContentPack(Ljava/lang/String;)Z
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0, p1}, Lio/polyvpn/ContentPackManager;->activate(Landroid/content/Context;Ljava/lang/String;)Z

    move-result v0

    return v0
.end method

.method public mozillaAuthStatus()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MozillaAuthManager;->status(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public mozillaAuthStart()V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MozillaAuthManager;->start(Landroid/app/Activity;)V

    return-void
.end method

.method public mozillaAuthLogout()V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MozillaAuthManager;->logout(Landroid/content/Context;)V

    return-void
.end method

# WARP identity relay: api.cloudflareclient.com for the JS side (register the device,
# patch warp_enabled). The call is on a raw TLS socket (io/polyvpn/WarpHttp, classes4.dex)
# because Android HttpURLConnection refuses the PATCH method; routing is tunnel-proxy
# first while the VPN is connected, direct otherwise (same rule as Bridge$10).
.method public warpReq(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    # params p1..p5 -> v1..v5 so the 6-register constructor call fits invoke-direct/range
    new-instance v0, Lio/polyvpn/WarpHttp;

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    move-object/from16 v3, p3

    move-object/from16 v4, p4

    move-object/from16 v5, p5

    invoke-direct/range {v0 .. v5}, Lio/polyvpn/WarpHttp;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    new-instance v5, Ljava/lang/Thread;

    invoke-direct {v5, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v5}, Ljava/lang/Thread;->start()V

    return-void
.end method
