.class Lio/polyvpn/MainActivity$Bridge$2;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity$Bridge;->tcpPing(Ljava/lang/String;Ljava/lang/String;I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lio/polyvpn/MainActivity$Bridge;

.field final synthetic val$host:Ljava/lang/String;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$port:I


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity$Bridge;Ljava/lang/String;ILjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 468
    iput-object p1, p0, Lio/polyvpn/MainActivity$Bridge$2;->this$1:Lio/polyvpn/MainActivity$Bridge;

    iput-object p2, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$host:Ljava/lang/String;

    iput p3, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$port:I

    iput-object p4, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$id:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 471
    iget-object v0, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$host:Ljava/lang/String;

    iget v1, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$port:I

    const/16 v2, 0xbb8

    invoke-static {v0, v1, v2}, Lio/polyvpn/MainActivity;->tcp(Ljava/lang/String;II)J

    move-result-wide v0

    .line 472
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "window.__tping && window.__tping("

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v3, p0, Lio/polyvpn/MainActivity$Bridge$2;->val$id:Ljava/lang/String;

    invoke-static {v3}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, ","

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, ")"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lio/polyvpn/MainActivity;->js(Ljava/lang/String;)V

    return-void
.end method
