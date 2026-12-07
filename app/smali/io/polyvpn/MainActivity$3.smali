.class Lio/polyvpn/MainActivity$3;
.super Landroid/webkit/WebViewClient;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lio/polyvpn/MainActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lio/polyvpn/MainActivity;


# direct methods
.method constructor <init>(Lio/polyvpn/MainActivity;)V
    .locals 0

    .line 116
    iput-object p1, p0, Lio/polyvpn/MainActivity$3;->this$0:Lio/polyvpn/MainActivity;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Ljava/lang/String;)Z
    .locals 0

    .line 119
    const-string p1, "file:"

    invoke-virtual {p2, p1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x0

    return p1

    .line 120
    :cond_0
    iget-object p1, p0, Lio/polyvpn/MainActivity$3;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {p1, p2}, Lio/polyvpn/MainActivity;->access$200(Lio/polyvpn/MainActivity;Ljava/lang/String;)V

    const/4 p1, 0x1

    return p1
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 1

    iget-object v0, p0, Lio/polyvpn/MainActivity$3;->this$0:Lio/polyvpn/MainActivity;

    invoke-static {v0, p2}, Lio/polyvpn/ContentPackManager;->interceptAsset(Landroid/content/Context;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;

    move-result-object v0

    if-eqz v0, :cond_0

    return-object v0

    :cond_0
    invoke-super {p0, p1, p2}, Landroid/webkit/WebViewClient;->shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;

    move-result-object v0

    return-object v0
.end method
