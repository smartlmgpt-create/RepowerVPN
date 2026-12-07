.class public Lio/polyvpn/VpnSvc;
.super Landroid/net/VpnService;
.source "VpnSvc.java"

# interfaces
.implements Llibv2ray/CoreCallbackHandler;


# static fields
.field static final ACTION_CONNECT:Ljava/lang/String; = "connect"

.field static final ACTION_STOP:Ljava/lang/String; = "stop"

.field private static final CHANNEL:Ljava/lang/String; = "vpn"

.field static final LOG:Ljava/lang/StringBuilder;

.field private static channelMade:Z = false

.field static rx0:J = 0x0L

.field static volatile state:Ljava/lang/String; = "disconnected"

.field static tx0:J


# instance fields
.field private core:Llibv2ray/CoreController;

.field private volatile curName:Ljava/lang/String;

.field private volatile session:I

.field private tun:Landroid/os/ParcelFileDescriptor;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 26
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sput-object v0, Lio/polyvpn/VpnSvc;->LOG:Ljava/lang/StringBuilder;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 17
    invoke-direct {p0}, Landroid/net/VpnService;-><init>()V

    const/4 v0, 0x0

    .line 24
    iput v0, p0, Lio/polyvpn/VpnSvc;->session:I

    .line 196
    const-string v0, ""

    iput-object v0, p0, Lio/polyvpn/VpnSvc;->curName:Ljava/lang/String;

    return-void
.end method

.method static synthetic access$000(Lio/polyvpn/VpnSvc;Ljava/lang/String;I)V
    .locals 0

    .line 17
    invoke-direct {p0, p1, p2}, Lio/polyvpn/VpnSvc;->connect(Ljava/lang/String;I)V

    return-void
.end method

.method static synthetic access$100(Lio/polyvpn/VpnSvc;)V
    .locals 0

    .line 17
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopAll()V

    return-void
.end method

.method static synthetic access$200(Lio/polyvpn/VpnSvc;)Llibv2ray/CoreController;
    .locals 0

    .line 17
    iget-object p0, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    return-object p0
.end method

.method static synthetic access$300(Lio/polyvpn/VpnSvc;)I
    .locals 0

    .line 17
    iget p0, p0, Lio/polyvpn/VpnSvc;->session:I

    return p0
.end method

.method static synthetic access$400(Lio/polyvpn/VpnSvc;)Z
    .locals 0

    .line 17
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->screenOn()Z

    move-result p0

    return p0
.end method

.method static synthetic access$500(J)Ljava/lang/String;
    .locals 0

    .line 17
    invoke-static {p0, p1}, Lio/polyvpn/VpnSvc;->speed(J)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$600(J)Ljava/lang/String;
    .locals 0

    .line 17
    invoke-static {p0, p1}, Lio/polyvpn/VpnSvc;->total(J)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$700(Lio/polyvpn/VpnSvc;)Ljava/lang/String;
    .locals 0

    .line 17
    iget-object p0, p0, Lio/polyvpn/VpnSvc;->curName:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic access$800(Lio/polyvpn/VpnSvc;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;
    .locals 0

    .line 17
    invoke-direct {p0, p1, p2, p3}, Lio/polyvpn/VpnSvc;->notification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;

    move-result-object p0

    return-object p0
.end method

.method private declared-synchronized connect(Ljava/lang/String;I)V
    .locals 9

    monitor-enter p0

    # no outbound-interface injection: Xray on Android must not get autoOutboundsInterface (netlink is denied)
    .line 85
    :try_start_0
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopCore()V

    iget-object v8, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    .line 86
    const-string v0, "connecting"

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->setState(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 88
    .line 88
    :try_start_1
    new-instance v0, Landroid/net/VpnService$Builder;

    invoke-direct {v0, p0}, Landroid/net/VpnService$Builder;-><init>(Landroid/net/VpnService;)V

    const/high16 v1, 0x7f030000

    .line 89
    invoke-virtual {p0, v1}, Lio/polyvpn/VpnSvc;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/net/VpnService$Builder;->setSession(Ljava/lang/String;)Landroid/net/VpnService$Builder;

    const/16 v1, 0x5dc

    .line 90
    invoke-virtual {v0, v1}, Landroid/net/VpnService$Builder;->setMtu(I)Landroid/net/VpnService$Builder;

    .line 91
    const-string v1, "10.111.222.1"

    const/16 v2, 0x1e

    invoke-virtual {v0, v1, v2}, Landroid/net/VpnService$Builder;->addAddress(Ljava/lang/String;I)Landroid/net/VpnService$Builder;

    const-string v1, "fd00:1111:2222:1::1"

    const/16 v2, 0x80

    invoke-virtual {v0, v1, v2}, Landroid/net/VpnService$Builder;->addAddress(Ljava/lang/String;I)Landroid/net/VpnService$Builder;

    .line 92
    const-string v1, "0.0.0.0"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/net/VpnService$Builder;->addRoute(Ljava/lang/String;I)Landroid/net/VpnService$Builder;

    const-string v1, "::"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/net/VpnService$Builder;->addRoute(Ljava/lang/String;I)Landroid/net/VpnService$Builder;

    .line 93
    const-string v1, "1.1.1.1"

    invoke-virtual {v0, v1}, Landroid/net/VpnService$Builder;->addDnsServer(Ljava/lang/String;)Landroid/net/VpnService$Builder;

    .line 94
    const-string v1, "8.8.8.8"

    invoke-virtual {v0, v1}, Landroid/net/VpnService$Builder;->addDnsServer(Ljava/lang/String;)Landroid/net/VpnService$Builder;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 96
    :try_start_2
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getPackageName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/net/VpnService$Builder;->addDisallowedApplication(Ljava/lang/String;)Landroid/net/VpnService$Builder;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 100
    :catch_0
    :try_start_3
    const-string v1, "app"

    invoke-virtual {p0, v1, v2}, Lio/polyvpn/VpnSvc;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    const-string v3, "bypass"

    const-string v4, ""

    invoke-interface {v1, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 102
    const-string v3, ","

    invoke-virtual {v1, v3}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    array-length v3, v1

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_0
    if-ge v4, v3, :cond_2

    aget-object v6, v1, v4

    .line 103
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    .line 104
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v7

    if-eqz v7, :cond_1

    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getPackageName()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    if-eqz v7, :cond_0

    goto :goto_1

    .line 106
    :cond_0
    :try_start_4
    invoke-virtual {v0, v6}, Landroid/net/VpnService$Builder;->addDisallowedApplication(Ljava/lang/String;)Landroid/net/VpnService$Builder;
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_1
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    add-int/lit8 v5, v5, 0x1

    :catch_1
    :cond_1
    :goto_1
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_2
    if-lez v5, :cond_3

    .line 111
    :try_start_5
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "outside the VPN: "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " apps"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 112
    :cond_3
    invoke-virtual {v0}, Landroid/net/VpnService$Builder;->establish()Landroid/os/ParcelFileDescriptor;

    move-result-object v0

    if-eqz v0, :cond_8

    iput-object v0, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    if-eqz v8, :old_tun_replaced

    if-eq v8, v0, :old_tun_replaced

    invoke-direct {p0, v8}, Lio/polyvpn/VpnSvc;->closeTunDescriptor(Landroid/os/ParcelFileDescriptor;)V

    :old_tun_replaced
    if-eqz v0, :cond_8

    .line 114
    const-string v0, "tun ok, starting core"

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 115
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lgo/Seq;->setContext(Landroid/content/Context;)V

    .line 116
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    const-string v1, ""

    invoke-static {v0, v1}, Llibv2ray/Libv2ray;->initCoreEnv(Ljava/lang/String;Ljava/lang/String;)V

    .line 117
    invoke-static {p0}, Llibv2ray/Libv2ray;->newCoreController(Llibv2ray/CoreCallbackHandler;)Llibv2ray/CoreController;

    move-result-object v0

    iput-object v0, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    .line 118
    iget-object v1, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    invoke-virtual {v1}, Landroid/os/ParcelFileDescriptor;->getFd()I

    move-result v1

    invoke-virtual {v0, p1, v1}, Llibv2ray/CoreController;->startLoop(Ljava/lang/String;I)V

    .line 119
    const-string p1, "core started"

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 120
    invoke-direct {p0, p2}, Lio/polyvpn/VpnSvc;->speedLoop(I)V

    .line 121
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/NotifyJob;->schedule(Landroid/content/Context;)V

    .line 122
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    .line 123
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/VpnSvc$3;

    invoke-direct {v1, p0, p1}, Lio/polyvpn/VpnSvc$3;-><init>(Lio/polyvpn/VpnSvc;Landroid/content/Context;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 138
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 139
    iget-object p1, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    invoke-virtual {p1}, Llibv2ray/CoreController;->getIsRunning()Z

    move-result p1

    if-eqz p1, :cond_7

    .line 140
    const-string p1, "checking"

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->setState(Ljava/lang/String;)V

    const-wide/16 v0, -0x1

    :goto_2
    const/4 p1, 0x2

    const-wide/16 v3, 0x0

    if-ge v2, p1, :cond_4

    cmp-long p1, v0, v3

    if-gtz p1, :cond_4

    .line 142
    iget p1, p0, Lio/polyvpn/VpnSvc;->session:I
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    if-ne p2, p1, :cond_4

    .line 144
    :try_start_6
    iget-object p1, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    const-string v3, "https://www.gstatic.com/generate_204"

    invoke-virtual {p1, v3}, Llibv2ray/CoreController;->measureDelay(Ljava/lang/String;)J

    move-result-wide v0

    .line 145
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "ping "

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, " ms"

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    goto :goto_3

    :catchall_0
    move-exception p1

    .line 147
    :try_start_7
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "ping failed: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    :goto_3
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 150
    :cond_4
    iget p1, p0, Lio/polyvpn/VpnSvc;->session:I
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    if-eq p2, p1, :cond_5

    monitor-exit p0

    return-void

    :cond_5
    cmp-long p1, v0, v3

    if-lez p1, :cond_6

    .line 151
    :try_start_8
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "connected:"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    goto :goto_4

    :cond_6
    const-string p1, "noping"

    :goto_4
    invoke-static {p1}, Lio/polyvpn/VpnSvc;->setState(Ljava/lang/String;)V

    goto :goto_5

    .line 139
    :cond_7
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "core not running"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    .line 113
    :cond_8
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "VPN permission missing"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    :catchall_1
    move-exception p1

    .line 153
    :try_start_9
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "connect failed: "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 154
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopCore()V

    .line 155
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "error:"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->setState(Ljava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 157
    :try_start_a
    iget-object v0, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    if-eqz v0, :remove_failed_connection_notification

    const v0, 0x7f030000

    invoke-virtual {p0, v0}, Lio/polyvpn/VpnSvc;->getString(I)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->failureStatus()Ljava/lang/String;

    move-result-object v1

    iget-object v2, p0, Lio/polyvpn/VpnSvc;->curName:Ljava/lang/String;

    invoke-direct {p0, v0, v1, v2}, Lio/polyvpn/VpnSvc;->notification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;

    move-result-object v0

    const/4 p1, 0x1

    invoke-virtual {p0, p1, v0}, Lio/polyvpn/VpnSvc;->startForeground(ILandroid/app/Notification;)V

    goto :try_end_a

    :remove_failed_connection_notification
    const/4 p1, 0x1

    invoke-virtual {p0, p1}, Lio/polyvpn/VpnSvc;->stopForeground(Z)V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    .line 161
    :catchall_2
    :goto_5
    monitor-exit p0

    return-void

    :catchall_3
    move-exception p1

    :try_start_b
    monitor-exit p0
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    goto :goto_7

    :goto_6
    throw p1

    :goto_7
    goto :goto_6
.end method

.method static log(Ljava/lang/String;)V
    .locals 4

    .line 29
    sget-object v0, Lio/polyvpn/VpnSvc;->LOG:Ljava/lang/StringBuilder;

    monitor-enter v0

    .line 30
    :try_start_0
    new-instance v1, Ljava/text/SimpleDateFormat;

    const-string v2, "HH:mm:ss"

    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v1, v2, v3}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    .line 31
    new-instance v2, Ljava/util/Date;

    invoke-direct {v2}, Ljava/util/Date;-><init>()V

    invoke-virtual {v1, v2}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "  "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 p0, 0xa

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 32
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result p0

    const/16 v1, 0x1f40

    if-le p0, v1, :cond_0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result p0

    add-int/lit16 p0, p0, -0x1770

    const/4 v1, 0x0

    invoke-virtual {v0, v1, p0}, Ljava/lang/StringBuilder;->delete(II)Ljava/lang/StringBuilder;

    .line 33
    :cond_0
    monitor-exit v0

    return-void

    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0
.end method

.method private notification(Ljava/lang/String;)Landroid/app/Notification;
    .locals 2

    .line 263
    const-string v0, ""

    if-nez p1, :cond_0

    move-object p1, v0

    :cond_0
    iput-object p1, p0, Lio/polyvpn/VpnSvc;->curName:Ljava/lang/String;

    .line 264
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v1, "\ud83d\udfe2 "

    invoke-direct {p1, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, p0, Lio/polyvpn/VpnSvc;->curName:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, v0, v0}, Lio/polyvpn/VpnSvc;->notification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;

    move-result-object p1

    return-object p1
.end method

.method private notification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;
    .locals 8

    .line 275
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Lio/polyvpn/VpnSvc;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 277
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1a

    const/high16 v3, 0x7f030000

    const/4 v4, 0x1

    if-lt v1, v2, :cond_1

    .line 278
    sget-boolean v1, Lio/polyvpn/VpnSvc;->channelMade:Z

    const-string v2, "vpn"

    if-nez v1, :cond_0

    .line 279
    new-instance v1, Landroid/app/NotificationChannel;

    invoke-virtual {p0, v3}, Lio/polyvpn/VpnSvc;->getString(I)Ljava/lang/String;

    move-result-object v5

    const/4 v6, 0x2

    invoke-direct {v1, v2, v5, v6}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 280
    sput-boolean v4, Lio/polyvpn/VpnSvc;->channelMade:Z

    .line 282
    :cond_0
    new-instance v0, Landroid/app/Notification$Builder;

    invoke-direct {v0, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_0

    .line 284
    :cond_1
    new-instance v0, Landroid/app/Notification$Builder;

    invoke-direct {v0, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    .line 286
    :goto_0
    new-instance v1, Landroid/content/Intent;

    const-class v2, Lio/polyvpn/MainActivity;

    invoke-direct {v1, p0, v2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 287
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/high16 v5, 0x4000000

    const/16 v6, 0x17

    const/4 v7, 0x0

    if-lt v2, v6, :cond_2

    const/high16 v2, 0x4000000

    goto :goto_1

    :cond_2
    const/4 v2, 0x0

    :goto_1
    invoke-static {p0, v7, v1, v2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v1

    .line 288
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_3

    move-object v2, p1

    goto :goto_2

    :cond_3
    invoke-virtual {p0, v3}, Lio/polyvpn/VpnSvc;->getString(I)Ljava/lang/String;

    move-result-object v2

    :goto_2
    invoke-virtual {v0, v2}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object v2

    .line 289
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v3

    if-lez v3, :cond_4

    move-object p1, p2

    :cond_4
    invoke-virtual {v2, p1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object p1

    const/high16 p2, 0x7f020000

    .line 290
    invoke-virtual {p1, p2}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object p1

    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    move-result-object p1

    invoke-virtual {p1, v4}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    move-result-object p1

    invoke-virtual {p1, v4}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;

    move-result-object p1

    invoke-virtual {p1, v7}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;

    const-string p1, "service"

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;

    move-result-object v0

    const/4 p1, -0x1

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setPriority(I)Landroid/app/Notification$Builder;

    move-result-object v0

    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;

    .line 291
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_5

    invoke-virtual {v0, p3}, Landroid/app/Notification$Builder;->setSubText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 292
    :cond_5
    new-instance p1, Landroid/content/Intent;

    const-class p2, Lio/polyvpn/VpnSvc;

    invoke-direct {p1, p0, p2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 293
    const-string p2, "stop"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 294
    sget p2, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt p2, v6, :cond_6

    goto :goto_3

    :cond_6
    const/4 v5, 0x0

    :goto_3
    invoke-static {p0, v4, p1, v5}, Landroid/app/PendingIntent;->getService(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p1

    .line 295
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "\u23f9 "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopLabel()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const p3, 0x1080038

    invoke-virtual {v0, p3, p2, p1}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 296
    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    return-object p1
.end method

.method private screenOn()Z
    .locals 3

    .line 212
    :try_start_0
    const-string v0, "power"

    invoke-virtual {p0, v0}, Lio/polyvpn/VpnSvc;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    .line 213
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x14

    if-lt v1, v2, :cond_0

    invoke-virtual {v0}, Landroid/os/PowerManager;->isInteractive()Z

    move-result v0

    return v0

    :cond_0
    invoke-virtual {v0}, Landroid/os/PowerManager;->isScreenOn()Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return v0

    :catchall_0
    const/4 v0, 0x1

    return v0
.end method

.method private static setState(Ljava/lang/String;)V
    .locals 3

    .line 45
    const-string v0, "connected"

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    sget-object v1, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 46
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v0

    const/4 v1, 0x0

    .line 47
    aget-wide v1, v0, v1

    sput-wide v1, Lio/polyvpn/VpnSvc;->rx0:J

    const/4 v1, 0x1

    .line 48
    aget-wide v1, v0, v1

    sput-wide v1, Lio/polyvpn/VpnSvc;->tx0:J

    .line 50
    :cond_0
    sput-object p0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    .line 51
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "state: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 52
    invoke-static {p0}, Lio/polyvpn/MainActivity;->emit(Ljava/lang/String;)V

    return-void
.end method

.method private static speed(J)Ljava/lang/String;
    .locals 5

    const-wide/16 v0, 0x400

    cmp-long v2, p0, v0

    if-gez v2, :cond_0

    .line 199
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string p0, " B/s"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    const-wide/32 v2, 0x100000

    cmp-long v4, p0, v2

    if-gez v4, :cond_1

    .line 200
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    div-long/2addr p0, v0

    invoke-virtual {v2, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string p0, " KB/s"

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 201
    :cond_1
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x4130000000000000L    # 1048576.0

    invoke-static {p0, p1}, Ljava/lang/Double;->isNaN(D)Z

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    const/4 p1, 0x1

    new-array p1, p1, [Ljava/lang/Object;

    const/4 v1, 0x0

    aput-object p0, p1, v1

    const-string p0, "%.1f MB/s"

    invoke-static {v0, p0, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private speedLoop(I)V
    .locals 2

    .line 221
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lio/polyvpn/VpnSvc$4;

    invoke-direct {v1, p0, p1}, Lio/polyvpn/VpnSvc$4;-><init>(Lio/polyvpn/VpnSvc;I)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 259
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method private declared-synchronized stopAll()V
    .locals 2

    monitor-enter p0

    .line 164
    :try_start_0
    iget v0, p0, Lio/polyvpn/VpnSvc;->session:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lio/polyvpn/VpnSvc;->session:I

    .line 165
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopCore()V

    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->closeTun()V

    .line 166
    invoke-virtual {p0, v1}, Lio/polyvpn/VpnSvc;->stopForeground(Z)V

    .line 167
    const-string v0, "disconnected"

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->setState(Ljava/lang/String;)V

    .line 168
    invoke-virtual {p0}, Lio/polyvpn/VpnSvc;->stopSelf()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 169
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method private stopCore()V
    .locals 1

    .line 173
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Llibv2ray/CoreController;->getIsRunning()Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    invoke-virtual {v0}, Llibv2ray/CoreController;->stopLoop()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_0
    const/4 v0, 0x0

    iput-object v0, p0, Lio/polyvpn/VpnSvc;->core:Llibv2ray/CoreController;

    return-void
.end method

.method private closeTun()V
    .locals 2

    iget-object v0, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    if-eqz v0, :done

    const/4 v1, 0x0

    iput-object v1, p0, Lio/polyvpn/VpnSvc;->tun:Landroid/os/ParcelFileDescriptor;

    invoke-direct {p0, v0}, Lio/polyvpn/VpnSvc;->closeTunDescriptor(Landroid/os/ParcelFileDescriptor;)V

    :done
    return-void
.end method

.method private closeTunDescriptor(Landroid/os/ParcelFileDescriptor;)V
    .locals 3

    if-eqz p1, :done

    :try_start_close_tun
    invoke-virtual {p1}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_close_tun
    .catch Ljava/lang/Exception; {:try_start_close_tun .. :try_end_close_tun} :catch_close_tun

    goto :done

    :catch_close_tun
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "tun close: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    :done
    return-void
.end method

.method private failureStatus()Ljava/lang/String;
    .locals 3

    const-string v0, "app"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lio/polyvpn/VpnSvc;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "lang"

    const-string v2, "fa"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "en"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :check_russian

    const-string v0, "Connection failed; traffic stays blocked until retry or VPN disconnect."

    const-string v1, "notificationFailure"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :check_russian
    const-string v1, "ru"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :use_persian

    const-string v0, "\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u043f\u043e\u0434\u043a\u043b\u044e\u0447\u0438\u0442\u044c\u0441\u044f; \u0442\u0440\u0430\u0444\u0438\u043a \u0437\u0430\u0431\u043b\u043e\u043a\u0438\u0440\u043e\u0432\u0430\u043d \u0434\u043e \u043f\u043e\u0432\u0442\u043e\u0440\u0430 \u0438\u043b\u0438 \u043e\u0442\u043a\u043b\u044e\u0447\u0435\u043d\u0438\u044f VPN."

    const-string v1, "notificationFailure"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :use_persian
    const-string v0, "\u0627\u062a\u0635\u0627\u0644 \u0628\u0631\u0642\u0631\u0627\u0631 \u0646\u0634\u062f\u061b \u062a\u0631\u0627\u0641\u06cc\u06a9 \u062a\u0627 \u062a\u0644\u0627\u0634 \u0645\u062c\u062f\u062f \u06cc\u0627 \u0642\u0637\u0639 VPN \u0645\u0633\u062f\u0648\u062f \u0645\u06cc\u200c\u0645\u0627\u0646\u062f."

    const-string v1, "notificationFailure"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private stopLabel()Ljava/lang/String;
    .locals 3

    .line 270
    const-string v0, "app"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lio/polyvpn/VpnSvc;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "lang"

    const-string v2, "fa"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 271
    const-string v1, "en"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v0, "Disconnect"

    const-string v1, "notificationDisconnect"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_0
    const-string v1, "ru"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "\u041e\u0442\u043a\u043b\u044e\u0447\u0438\u0442\u044c"

    const-string v1, "notificationDisconnect"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_1
    const-string v0, "\u0642\u0637\u0639 \u0627\u062a\u0635\u0627\u0644"

    const-string v1, "notificationDisconnect"

    invoke-static {p0, v1, v0}, Lio/polyvpn/ContentPackManager;->getNativeText(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private static total(J)Ljava/lang/String;
    .locals 6

    const-wide/32 v0, 0x100000

    cmp-long v2, p0, v0

    if-gez v2, :cond_0

    .line 205
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-wide/16 v1, 0x400

    div-long/2addr p0, v1

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string p0, " KB"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    const-wide/32 v0, 0x40000000

    const/4 v2, 0x0

    const/4 v3, 0x1

    cmp-long v4, p0, v0

    if-gez v4, :cond_1

    .line 206
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v4, 0x4130000000000000L    # 1048576.0

    invoke-static {p0, p1}, Ljava/lang/Double;->isNaN(D)Z

    div-double/2addr p0, v4

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    new-array p1, v3, [Ljava/lang/Object;

    aput-object p0, p1, v2

    const-string p0, "%.1f MB"

    invoke-static {v0, p0, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 207
    :cond_1
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v4, 0x41d0000000000000L    # 1.073741824E9

    invoke-static {p0, p1}, Ljava/lang/Double;->isNaN(D)Z

    div-double/2addr p0, v4

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    new-array p1, v3, [Ljava/lang/Object;

    aput-object p0, p1, v2

    const-string p0, "%.2f GB"

    invoke-static {v0, p0, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static traffic()[J
    .locals 7

    .line 39
    invoke-static {}, Landroid/os/Process;->myUid()I

    move-result v0

    .line 40
    invoke-static {v0}, Landroid/net/TrafficStats;->getUidRxBytes(I)J

    move-result-wide v1

    invoke-static {v0}, Landroid/net/TrafficStats;->getUidTxBytes(I)J

    move-result-wide v3

    const-wide/16 v5, 0x0

    cmp-long v0, v1, v5

    if-gez v0, :cond_0

    move-wide v1, v5

    :cond_0
    cmp-long v0, v3, v5

    if-gez v0, :cond_1

    move-wide v3, v5

    :cond_1
    const/4 v0, 0x2

    .line 41
    new-array v0, v0, [J

    const/4 v5, 0x0

    aput-wide v1, v0, v5

    const/4 v1, 0x1

    aput-wide v3, v0, v1

    return-object v0
.end method


# virtual methods
.method public onDestroy()V
    .locals 1

    .line 191
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopCore()V

    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->closeTun()V

    .line 192
    const-string v0, "disconnected"

    sput-object v0, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    .line 193
    invoke-super {p0}, Landroid/net/VpnService;->onDestroy()V

    return-void
.end method

.method public onEmitStatus(JLjava/lang/String;)J
    .locals 0

    .line 312
    new-instance p1, Ljava/lang/StringBuilder;

    const-string p2, "core: "

    invoke-direct {p1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    const-wide/16 p1, 0x0

    return-wide p1
.end method

.method public onRevoke()V
    .locals 0

    .line 186
    invoke-direct {p0}, Lio/polyvpn/VpnSvc;->stopAll()V

    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 2

    :try_start_0
    const-string v0, ""

    invoke-direct {p0, v0}, Lio/polyvpn/VpnSvc;->notification(Ljava/lang/String;)Landroid/app/Notification;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {p0, v1, v0}, Lio/polyvpn/VpnSvc;->startForeground(ILandroid/app/Notification;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto/16 :goto_0

    :catchall_0
    :try_start_1
    new-instance v0, Landroid/app/Notification$Builder;

    invoke-direct {v0, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    const/high16 v1, 0x7f020000

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {p0, v1, v0}, Lio/polyvpn/VpnSvc;->startForeground(ILandroid/app/Notification;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto/16 :goto_0

    :catchall_1
    :try_start_2
    new-instance v0, Landroid/app/Notification;

    invoke-direct {v0}, Landroid/app/Notification;-><init>()V

    const/4 v1, 0x1

    invoke-virtual {p0, v1, v0}, Lio/polyvpn/VpnSvc;->startForeground(ILandroid/app/Notification;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :catchall_2
    :goto_0
    if-eqz p1, :cond_0

    .line 57
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object p2

    goto :goto_1

    :cond_0
    const/4 p2, 0x0

    .line 58
    :goto_1
    const-string p3, "connect"

    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_2

    .line 59
    const-string p2, "config"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 60
    const-string p3, "name"

    invoke-virtual {p1, p3}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const/4 p3, 0x1

    if-nez p1, :cond_1

    .line 62
    :try_start_3
    const-string p1, ""

    goto :goto_2

    :catchall_3
    move-exception p1

    goto :goto_3

    :cond_1
    :goto_2
    invoke-direct {p0, p1}, Lio/polyvpn/VpnSvc;->notification(Ljava/lang/String;)Landroid/app/Notification;

    move-result-object p1

    invoke-virtual {p0, p3, p1}, Lio/polyvpn/VpnSvc;->startForeground(ILandroid/app/Notification;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    goto :goto_4

    .line 64
    :goto_3
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "notification: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 66
    :goto_4
    iget p1, p0, Lio/polyvpn/VpnSvc;->session:I

    add-int/2addr p1, p3

    iput p1, p0, Lio/polyvpn/VpnSvc;->session:I

    .line 67
    new-instance p3, Ljava/lang/Thread;

    new-instance v0, Lio/polyvpn/VpnSvc$1;

    invoke-direct {v0, p0, p2, p1}, Lio/polyvpn/VpnSvc$1;-><init>(Lio/polyvpn/VpnSvc;Ljava/lang/String;I)V

    invoke-direct {p3, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 72
    invoke-virtual {p3}, Ljava/lang/Thread;->start()V

    goto :goto_5

    .line 73
    :cond_2
    const-string p1, "stop"

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    .line 74
    new-instance p1, Ljava/lang/Thread;

    new-instance p2, Lio/polyvpn/VpnSvc$2;

    invoke-direct {p2, p0}, Lio/polyvpn/VpnSvc$2;-><init>(Lio/polyvpn/VpnSvc;)V

    invoke-direct {p1, p2}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 79
    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    :cond_3
    :goto_5
    const/4 p1, 0x2

    return p1
.end method

.method public shutdown()J
    .locals 2

    const-wide/16 v0, 0x0

    return-wide v0
.end method

.method public startup()J
    .locals 2

    const-wide/16 v0, 0x0

    return-wide v0
.end method
