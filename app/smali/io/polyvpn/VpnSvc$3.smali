.class Lio/polyvpn/VpnSvc$3;
.super Ljava/lang/Object;
.source "VpnSvc.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/VpnSvc;->connect(Ljava/lang/String;I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/VpnSvc;

.field final synthetic val$ctx:Landroid/content/Context;


# direct methods
.method constructor <init>(Lio/polyvpn/VpnSvc;Landroid/content/Context;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 123
    iput-object p1, p0, Lio/polyvpn/VpnSvc$3;->this$0:Lio/polyvpn/VpnSvc;

    iput-object p2, p0, Lio/polyvpn/VpnSvc$3;->val$ctx:Landroid/content/Context;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 126
    :goto_0
    iget-object v0, p0, Lio/polyvpn/VpnSvc$3;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->access$200(Lio/polyvpn/VpnSvc;)Llibv2ray/CoreController;

    move-result-object v0

    if-eqz v0, :cond_1

    const-wide/32 v0, 0x124f80

    .line 128
    :try_start_0
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    .line 129
    iget-object v0, p0, Lio/polyvpn/VpnSvc$3;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->access$200(Lio/polyvpn/VpnSvc;)Llibv2ray/CoreController;

    move-result-object v0

    if-nez v0, :cond_0

    goto :goto_1

    .line 130
    :cond_0
    iget-object v0, p0, Lio/polyvpn/VpnSvc$3;->val$ctx:Landroid/content/Context;

    invoke-static {v0}, Lio/polyvpn/NotifyJob;->check(Landroid/content/Context;)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    .line 134
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "notify: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    goto :goto_0

    :catch_0
    :cond_1
    :goto_1
    return-void
.end method
