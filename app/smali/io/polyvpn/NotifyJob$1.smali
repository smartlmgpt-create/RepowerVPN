.class Lio/polyvpn/NotifyJob$1;
.super Ljava/lang/Object;
.source "NotifyJob.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/NotifyJob;->onStartJob(Landroid/app/job/JobParameters;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/NotifyJob;

.field final synthetic val$params:Landroid/app/job/JobParameters;


# direct methods
.method constructor <init>(Lio/polyvpn/NotifyJob;Landroid/app/job/JobParameters;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 60
    iput-object p1, p0, Lio/polyvpn/NotifyJob$1;->this$0:Lio/polyvpn/NotifyJob;

    iput-object p2, p0, Lio/polyvpn/NotifyJob$1;->val$params:Landroid/app/job/JobParameters;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 64
    :try_start_0
    iget-object v0, p0, Lio/polyvpn/NotifyJob$1;->this$0:Lio/polyvpn/NotifyJob;

    invoke-static {v0}, Lio/polyvpn/NotifyJob;->check(Landroid/content/Context;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    .line 66
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "notify: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    .line 68
    :goto_0
    iget-object v0, p0, Lio/polyvpn/NotifyJob$1;->this$0:Lio/polyvpn/NotifyJob;

    iget-object v1, p0, Lio/polyvpn/NotifyJob$1;->val$params:Landroid/app/job/JobParameters;

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lio/polyvpn/NotifyJob;->jobFinished(Landroid/app/job/JobParameters;Z)V

    return-void
.end method
