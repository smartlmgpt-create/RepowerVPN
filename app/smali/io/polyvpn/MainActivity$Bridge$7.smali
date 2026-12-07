.class Lio/polyvpn/MainActivity$Bridge$7;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->connect(Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$config:Ljava/lang/String;

.field final synthetic val$name:Ljava/lang/String;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 635
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$7;->val$config:Ljava/lang/String;

    iput-object p3, p0, Lio/polyvpn/MainActivity$Bridge$7;->val$name:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 638
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$7;->val$config:Ljava/lang/String;

    invoke-static {v0, v1}, Lio/polyvpn/MainActivity;->access$1102(Lio/polyvpn/MainActivity;Ljava/lang/String;)Ljava/lang/String;

    .line 639
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$7;->val$name:Ljava/lang/String;

    invoke-static {v0, v1}, Lio/polyvpn/MainActivity;->access$1202(Lio/polyvpn/MainActivity;Ljava/lang/String;)Ljava/lang/String;

    .line 641
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Landroid/net/VpnService;->prepare(Landroid/content/Context;)Landroid/content/Intent;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 643
    const-string v1, "asking VPN permission"

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 644
    iget-object v1, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v1, v1, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    const/16 v2, 0x7d1

    invoke-virtual {v1, v0, v2}, Lio/polyvpn/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V

    return-void

    .line 645
    :cond_0
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$7;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iget-object v0, v0, Lio/polyvpn/MainActivity$Bridge;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0}, Lio/polyvpn/MainActivity;->access$1300(Lio/polyvpn/MainActivity;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    move-exception v0

    .line 647
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "connect: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 648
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
