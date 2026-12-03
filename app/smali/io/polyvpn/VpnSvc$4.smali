.class Lio/polyvpn/VpnSvc$4;
.super Ljava/lang/Object;
.source "VpnSvc.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/VpnSvc;->speedLoop(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/VpnSvc;

.field final synthetic val$my:I


# direct methods
.method constructor <init>(Lio/polyvpn/VpnSvc;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 221
    iput-object p1, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    iput p2, p0, Lio/polyvpn/VpnSvc$4;->val$my:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 13

    .line 224
    iget-object v0, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    const-string v1, "notification"

    invoke-virtual {v0, v1}, Lio/polyvpn/VpnSvc;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 225
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v1

    .line 226
    :goto_0
    iget-object v2, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v2}, Lio/polyvpn/VpnSvc;->access$200(Lio/polyvpn/VpnSvc;)Llibv2ray/CoreController;

    move-result-object v2

    if-eqz v2, :cond_3

    iget v2, p0, Lio/polyvpn/VpnSvc$4;->val$my:I

    iget-object v3, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v3}, Lio/polyvpn/VpnSvc;->access$300(Lio/polyvpn/VpnSvc;)I

    move-result v3

    if-ne v2, v3, :cond_3

    const-wide/16 v2, 0x3e8

    .line 228
    :try_start_0
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    .line 232
    iget-object v2, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v2}, Lio/polyvpn/VpnSvc;->access$200(Lio/polyvpn/VpnSvc;)Llibv2ray/CoreController;

    move-result-object v2

    if-eqz v2, :cond_3

    iget v2, p0, Lio/polyvpn/VpnSvc$4;->val$my:I

    iget-object v3, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v3}, Lio/polyvpn/VpnSvc;->access$300(Lio/polyvpn/VpnSvc;)I

    move-result v3

    if-eq v2, v3, :cond_0

    goto/16 :goto_1

    .line 233
    :cond_0
    iget-object v2, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v2}, Lio/polyvpn/VpnSvc;->access$400(Lio/polyvpn/VpnSvc;)Z

    move-result v2

    if-nez v2, :cond_1

    .line 234
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v1

    const-wide/16 v2, 0xfa0

    .line 236
    :try_start_1
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_0

    .line 242
    :cond_1
    sget-object v2, Lio/polyvpn/VpnSvc;->state:Ljava/lang/String;

    const-string v3, "connected"

    invoke-virtual {v2, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_2

    .line 243
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v1

    goto :goto_0

    .line 246
    :cond_2
    invoke-static {}, Lio/polyvpn/VpnSvc;->traffic()[J

    move-result-object v2

    const/4 v3, 0x0

    .line 247
    aget-wide v4, v2, v3

    aget-wide v6, v1, v3

    sub-long/2addr v4, v6

    const-wide/16 v6, 0x0

    invoke-static {v6, v7, v4, v5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    const/4 v8, 0x1

    aget-wide v9, v2, v8

    aget-wide v11, v1, v8

    sub-long/2addr v9, v11

    invoke-static {v6, v7, v9, v10}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v9

    .line 249
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v11, "\u2193 "

    invoke-direct {v1, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {v4, v5}, Lio/polyvpn/VpnSvc;->access$500(J)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "     \u2191 "

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v9, v10}, Lio/polyvpn/VpnSvc;->access$500(J)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 250
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget-wide v9, v2, v3

    sget-wide v11, Lio/polyvpn/VpnSvc;->rx0:J

    sub-long/2addr v9, v11

    invoke-static {v6, v7, v9, v10}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v9

    invoke-static {v9, v10}, Lio/polyvpn/VpnSvc;->access$600(J)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "  \u2191 "

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    aget-wide v9, v2, v8

    sget-wide v11, Lio/polyvpn/VpnSvc;->tx0:J

    sub-long/2addr v9, v11

    invoke-static {v6, v7, v9, v10}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v5

    invoke-static {v5, v6}, Lio/polyvpn/VpnSvc;->access$600(J)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 252
    :try_start_2
    iget-object v4, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "\ud83d\udfe2 "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v6, p0, Lio/polyvpn/VpnSvc$4;->this$0:Lio/polyvpn/VpnSvc;

    invoke-static {v6}, Lio/polyvpn/VpnSvc;->access$700(Lio/polyvpn/VpnSvc;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5, v1, v3}, Lio/polyvpn/VpnSvc;->access$800(Lio/polyvpn/VpnSvc;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/app/Notification;

    move-result-object v1

    invoke-virtual {v0, v8, v1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    move-object v1, v2

    goto/16 :goto_0

    :catchall_0
    move-exception v0

    .line 254
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "speed notify: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    :catch_0
    :cond_3
    :goto_1
    return-void
.end method
