.class public final Lio/polyvpn/WarpHttp;
.super Ljava/lang/Object;
.source "WarpHttp.java"

# interfaces
.implements Ljava/lang/Runnable;


# static fields
.field private static final CLIENT_VERSION:Ljava/lang/String; = "a-6.35-4471"

.field private static final CONNECT_TIMEOUT:I = 0x3a98

.field private static final HOST:Ljava/lang/String; = "api.cloudflareclient.com"

.field private static final HTTPS_PORT:I = 0x1bb

.field private static final MAX_BODY:I = 0x400000

.field private static final PROXY_PORT:I = 0x2a39

.field private static final READ_TIMEOUT:I = 0x61a8

.field private static final UA:Ljava/lang/String; = "WARP for Android"


# instance fields
.field private final body:Ljava/lang/String;

.field private final extraHeaders:Ljava/lang/String;

.field private final id:Ljava/lang/String;

.field private final method:Ljava/lang/String;

.field private final url:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 1

    .line 55
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, ""

    if-nez p1, :cond_0

    move-object p1, v0

    .line 56
    :cond_0
    iput-object p1, p0, Lio/polyvpn/WarpHttp;->id:Ljava/lang/String;

    if-nez p2, :cond_1

    move-object p2, v0

    .line 57
    :cond_1
    iput-object p2, p0, Lio/polyvpn/WarpHttp;->url:Ljava/lang/String;

    if-eqz p3, :cond_3

    .line 58
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    if-nez p1, :cond_2

    goto :goto_0

    :cond_2
    invoke-virtual {p3}, Ljava/lang/String;->toUpperCase()Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    :cond_3
    :goto_0
    const-string p1, "GET"

    :goto_1
    iput-object p1, p0, Lio/polyvpn/WarpHttp;->method:Ljava/lang/String;

    if-nez p4, :cond_4

    move-object p4, v0

    .line 59
    :cond_4
    iput-object p4, p0, Lio/polyvpn/WarpHttp;->body:Ljava/lang/String;

    if-nez p5, :cond_5

    move-object p5, v0

    .line 60
    :cond_5
    iput-object p5, p0, Lio/polyvpn/WarpHttp;->extraHeaders:Ljava/lang/String;

    return-void
.end method

.method private connectThroughProxy(Ljava/net/Socket;Ljava/lang/String;I)V
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 140
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "CONNECT "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ":"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " HTTP/1.1\r\nHost: "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 141
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "\r\nUser-Agent: WARP for Android\r\n\r\n"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    .line 140
    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 143
    invoke-virtual {p1}, Ljava/net/Socket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p3

    const-string v0, "UTF-8"

    .line 144
    invoke-virtual {p2, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p2

    invoke-virtual {p3, p2}, Ljava/io/OutputStream;->write([B)V

    .line 145
    invoke-virtual {p3}, Ljava/io/OutputStream;->flush()V

    .line 146
    invoke-virtual {p1}, Ljava/net/Socket;->getInputStream()Ljava/io/InputStream;

    move-result-object p1

    .line 147
    new-instance p2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p2}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p3, 0x200

    new-array p3, p3, [B

    .line 150
    :cond_0
    invoke-virtual {p1, p3}, Ljava/io/InputStream;->read([B)I

    move-result v1

    if-gtz v1, :cond_1

    goto :goto_2

    :cond_1
    const/4 v2, 0x0

    .line 151
    invoke-virtual {p2, p3, v2, v1}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    .line 152
    invoke-virtual {p2}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v2

    add-int/lit8 v2, v2, -0x1

    const/4 v3, 0x3

    if-lt v2, v3, :cond_0

    .line 153
    invoke-virtual {p2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v4

    aget-byte v4, v4, v2

    const/16 v5, 0xa

    if-ne v4, v5, :cond_0

    .line 155
    invoke-virtual {p2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v4

    :goto_0
    const/4 v6, -0x1

    if-le v3, v2, :cond_2

    goto :goto_1

    .line 157
    :cond_2
    aget-byte v7, v4, v3

    if-ne v7, v5, :cond_5

    add-int/lit8 v7, v3, -0x1

    aget-byte v7, v4, v7

    const/16 v8, 0xd

    if-ne v7, v8, :cond_5

    add-int/lit8 v7, v3, -0x2

    aget-byte v7, v4, v7

    if-ne v7, v5, :cond_5

    add-int/lit8 v7, v3, -0x3

    aget-byte v7, v4, v7

    if-ne v7, v8, :cond_5

    move v1, v6

    :goto_1
    if-ne v1, v6, :cond_0

    .line 166
    :goto_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p2

    invoke-direct {p1, p2, v0}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    const-string p2, "HTTP/1.1 200"

    .line 167
    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_4

    const-string p2, "HTTP/1.0 200"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_3

    goto :goto_3

    .line 168
    :cond_3
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "proxy CONNECT refused: "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p1}, Lio/polyvpn/WarpHttp;->firstLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    :cond_4
    :goto_3
    return-void

    :cond_5
    add-int/lit8 v3, v3, 0x1

    goto :goto_0
.end method

.method private static dechunk([B)[B
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 262
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/4 v1, 0x0

    move v2, v1

    .line 264
    :goto_0
    array-length v3, p0

    if-lt v2, v3, :cond_0

    goto :goto_3

    :cond_0
    move v3, v2

    :goto_1
    add-int/lit8 v4, v3, 0x1

    .line 266
    array-length v5, p0

    if-ge v4, v5, :cond_2

    aget-byte v5, p0, v3

    const/16 v6, 0xd

    if-ne v5, v6, :cond_1

    aget-byte v5, p0, v4

    const/16 v6, 0xa

    if-ne v5, v6, :cond_1

    goto :goto_2

    :cond_1
    move v3, v4

    goto :goto_1

    .line 267
    :cond_2
    :goto_2
    array-length v5, p0

    if-lt v4, v5, :cond_3

    goto :goto_3

    .line 268
    :cond_3
    new-instance v4, Ljava/lang/String;

    sub-int v5, v3, v2

    const-string v6, "UTF-8"

    invoke-direct {v4, p0, v2, v5, v6}, Ljava/lang/String;-><init>([BIILjava/lang/String;)V

    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v2

    const/16 v4, 0x3b

    .line 269
    invoke-virtual {v2, v4}, Ljava/lang/String;->indexOf(I)I

    move-result v4

    if-ltz v4, :cond_4

    .line 270
    invoke-virtual {v2, v1, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    :cond_4
    const/16 v4, 0x10

    .line 273
    :try_start_0
    invoke-static {v2, v4}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I

    move-result v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v2, :cond_5

    .line 284
    :goto_3
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    return-object p0

    :cond_5
    add-int/lit8 v3, v3, 0x2

    add-int v4, v3, v2

    .line 279
    array-length v5, p0

    if-le v4, v5, :cond_6

    array-length v2, p0

    sub-int/2addr v2, v3

    .line 280
    :cond_6
    invoke-virtual {v0, p0, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    add-int/2addr v3, v2

    add-int/lit8 v2, v3, 0x2

    goto :goto_0

    .line 275
    :catchall_0
    new-instance p0, Ljava/lang/Exception;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "bad chunk size: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private doRequest(Z)[Ljava/lang/String;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 96
    invoke-static {}, Lio/polyvpn/NetworkPolicy;->requiresTunnel()Z

    move-result v5

    or-int/2addr p1, v5

    new-instance v0, Ljava/net/URL;

    iget-object v1, p0, Lio/polyvpn/WarpHttp;->url:Ljava/lang/String;

    invoke-direct {v0, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 97
    invoke-virtual {v0}, Ljava/net/URL;->getHost()Ljava/lang/String;

    move-result-object v1

    .line 98
    invoke-virtual {v0}, Ljava/net/URL;->getPort()I

    move-result v2

    if-lez v2, :cond_0

    invoke-virtual {v0}, Ljava/net/URL;->getPort()I

    move-result v2

    goto :goto_0

    :cond_0
    const/16 v2, 0x1bb

    .line 99
    :goto_0
    invoke-virtual {v0}, Ljava/net/URL;->getFile()Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 100
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v3

    if-nez v3, :cond_2

    :cond_1
    const-string v0, "/"

    :cond_2
    const/16 v3, 0x61a8

    const/16 v4, 0x3a98

    if-eqz p1, :cond_3

    .line 104
    new-instance p1, Ljava/net/Socket;

    invoke-direct {p1}, Ljava/net/Socket;-><init>()V

    .line 105
    new-instance v5, Ljava/net/InetSocketAddress;

    const-string v6, "127.0.0.1"

    const/16 v7, 0x2a39

    invoke-direct {v5, v6, v7}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-virtual {p1, v5, v4}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    .line 106
    invoke-virtual {p1, v3}, Ljava/net/Socket;->setSoTimeout(I)V

    .line 107
    invoke-direct {p0, p1, v1, v2}, Lio/polyvpn/WarpHttp;->connectThroughProxy(Ljava/net/Socket;Ljava/lang/String;I)V

    goto :goto_1

    .line 109
    :cond_3
    new-instance p1, Ljava/net/Socket;

    invoke-direct {p1}, Ljava/net/Socket;-><init>()V

    .line 110
    new-instance v5, Ljava/net/InetSocketAddress;

    invoke-static {v1}, Ljava/net/InetAddress;->getByName(Ljava/lang/String;)Ljava/net/InetAddress;

    move-result-object v6

    invoke-direct {v5, v6, v2}, Ljava/net/InetSocketAddress;-><init>(Ljava/net/InetAddress;I)V

    invoke-virtual {p1, v5, v4}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    .line 111
    invoke-virtual {p1, v3}, Ljava/net/Socket;->setSoTimeout(I)V

    :goto_1
    const/4 v3, 0x0

    .line 118
    :try_start_0
    sget-object v4, Lio/polyvpn/MainActivity;->current:Lio/polyvpn/MainActivity;

    if-eqz v4, :cond_4

    .line 119
    invoke-static {v4}, Lio/polyvpn/NotifyJob;->ssl(Landroid/content/Context;)Ljavax/net/ssl/SSLContext;

    move-result-object v4

    invoke-virtual {v4}, Ljavax/net/ssl/SSLContext;->getSocketFactory()Ljavax/net/ssl/SSLSocketFactory;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_4
    if-nez v3, :cond_5

    .line 123
    :try_start_1
    invoke-static {}, Ljavax/net/ssl/SSLSocketFactory;->getDefault()Ljavax/net/SocketFactory;

    move-result-object v3

    check-cast v3, Ljavax/net/ssl/SSLSocketFactory;

    :cond_5
    const/4 v4, 0x1

    .line 124
    invoke-virtual {v3, p1, v1, v2, v4}, Ljavax/net/ssl/SSLSocketFactory;->createSocket(Ljava/net/Socket;Ljava/lang/String;IZ)Ljava/net/Socket;

    move-result-object v2

    check-cast v2, Ljavax/net/ssl/SSLSocket;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 130
    :try_start_2
    invoke-virtual {v2}, Ljavax/net/ssl/SSLSocket;->startHandshake()V

    .line 131
    invoke-direct {p0, v2, v1, v0}, Lio/polyvpn/WarpHttp;->writeRequest(Ljava/net/Socket;Ljava/lang/String;Ljava/lang/String;)V

    .line 132
    invoke-direct {p0, v2}, Lio/polyvpn/WarpHttp;->readResponse(Ljava/net/Socket;)[Ljava/lang/String;

    move-result-object p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 134
    :try_start_3
    invoke-virtual {v2}, Ljavax/net/ssl/SSLSocket;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    :catchall_1
    return-object p1

    :catchall_2
    move-exception p1

    :try_start_4
    invoke-virtual {v2}, Ljavax/net/ssl/SSLSocket;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 135
    :catchall_3
    throw p1

    :catchall_4
    move-exception v0

    .line 126
    :try_start_5
    invoke-virtual {p1}, Ljava/net/Socket;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_5

    .line 127
    :catchall_5
    throw v0
.end method

.method private static firstLine(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    :cond_0
    const/16 v0, 0xa

    .line 289
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-lez v0, :cond_1

    const/4 v1, 0x0

    .line 290
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    :cond_1
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private readResponse(Ljava/net/Socket;)[Ljava/lang/String;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 207
    invoke-virtual {p1}, Ljava/net/Socket;->getInputStream()Ljava/io/InputStream;

    move-result-object p1

    .line 208
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x2000

    new-array v1, v1, [B

    const/4 v2, 0x0

    move v3, v2

    .line 211
    :cond_0
    invoke-virtual {p1, v1}, Ljava/io/InputStream;->read([B)I

    move-result v4

    if-gtz v4, :cond_1

    goto :goto_0

    .line 212
    :cond_1
    invoke-virtual {v0, v1, v2, v4}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    add-int/2addr v3, v4

    const v4, 0x404000

    if-le v3, v4, :cond_0

    .line 216
    :goto_0
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v4

    move p1, v2

    :goto_1
    add-int/lit8 v0, p1, 0x3

    .line 219
    array-length v1, v4

    const/4 v3, -0x1

    if-lt v0, v1, :cond_2

    move p1, v3

    goto :goto_2

    .line 220
    :cond_2
    aget-byte v1, v4, p1

    const/16 v5, 0xd

    if-ne v1, v5, :cond_8

    add-int/lit8 v1, p1, 0x1

    aget-byte v1, v4, v1

    const/16 v6, 0xa

    if-ne v1, v6, :cond_8

    add-int/lit8 v1, p1, 0x2

    aget-byte v1, v4, v1

    if-ne v1, v5, :cond_8

    aget-byte v0, v4, v0

    if-ne v0, v6, :cond_8

    :goto_2
    if-ltz p1, :cond_7

    .line 226
    new-instance v0, Ljava/lang/String;

    const-string v1, "UTF-8"

    invoke-direct {v0, v4, v2, p1, v1}, Ljava/lang/String;-><init>([BIILjava/lang/String;)V

    const-string v5, "\r\n"

    .line 227
    invoke-virtual {v0, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v6

    aget-object v6, v6, v2

    .line 230
    :try_start_0
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    const-string v7, "\\s+"

    invoke-virtual {v6, v7}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v6

    const/4 v7, 0x1

    .line 231
    aget-object v6, v6, v7

    invoke-static {v6}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_3

    :catchall_0
    move v6, v2

    .line 235
    :goto_3
    array-length v7, v4

    add-int/lit8 p1, p1, 0x4

    sub-int/2addr v7, p1

    new-array v8, v7, [B

    .line 236
    invoke-static {v4, p1, v8, v2, v7}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 238
    invoke-virtual {v0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object p1

    const-string v4, "transfer-encoding: chunked"

    invoke-virtual {p1, v4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p1

    .line 240
    invoke-virtual {v0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v4

    const-string v9, "content-length:"

    invoke-virtual {v4, v9}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v4

    if-nez p1, :cond_3

    if-ltz v4, :cond_3

    add-int/lit8 v4, v4, 0xf

    .line 243
    :try_start_1
    invoke-virtual {v0, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    aget-object v0, v0, v2

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 244
    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    :cond_3
    if-eqz p1, :cond_4

    .line 250
    new-instance p1, Ljava/lang/String;

    invoke-static {v8}, Lio/polyvpn/WarpHttp;->dechunk([B)[B

    move-result-object v0

    invoke-direct {p1, v0, v1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    goto :goto_4

    :cond_4
    if-ltz v3, :cond_5

    if-gt v3, v7, :cond_5

    .line 252
    new-instance p1, Ljava/lang/String;

    invoke-direct {p1, v8, v2, v3, v1}, Ljava/lang/String;-><init>([BIILjava/lang/String;)V

    goto :goto_4

    .line 254
    :cond_5
    new-instance p1, Ljava/lang/String;

    invoke-direct {p1, v8, v1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    .line 256
    :goto_4
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    const/high16 v1, 0x400000

    if-le v0, v1, :cond_6

    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    .line 257
    :cond_6
    invoke-static {v6}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v0

    filled-new-array {v0, p1}, [Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 225
    :cond_7
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "malformed HTTP answer"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    :cond_8
    add-int/lit8 p1, p1, 0x1

    goto/16 :goto_1
.end method

.method private reply(ILjava/lang/String;Ljava/lang/String;)V
    .locals 3

    const-string v0, ","

    .line 295
    :try_start_0
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "window.__warpResp && window.__warpResp("

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 296
    iget-object v2, p0, Lio/polyvpn/WarpHttp;->id:Ljava/lang/String;

    invoke-static {v2}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 297
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v1, ""

    if-nez p2, :cond_0

    move-object p2, v1

    .line 298
    :cond_0
    :try_start_1
    invoke-static {p2}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    if-nez p3, :cond_1

    move-object p3, v1

    .line 299
    :cond_1
    invoke-static {p3}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, ")"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    .line 295
    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lio/polyvpn/MainActivity;->js(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    return-void
.end method

.method private writeRequest(Ljava/net/Socket;Ljava/lang/String;Ljava/lang/String;)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "\n"

    const-string v1, "\r"

    .line 173
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    .line 174
    iget-object v3, p0, Lio/polyvpn/WarpHttp;->method:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const/16 v4, 0x20

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v3, " HTTP/1.1\r\nHost: "

    invoke-virtual {p3, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 175
    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "\r\nUser-Agent: WARP for Android\r\ncf-client-version: a-6.35-4471\r\nAccept: application/json\r\nConnection: close\r\n"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 180
    iget-object p2, p0, Lio/polyvpn/WarpHttp;->body:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    const-string p3, "\r\n"

    const-string v3, "UTF-8"

    if-lez p2, :cond_0

    const-string p2, "Content-Type: application/json; charset=UTF-8\r\nContent-Length: "

    .line 181
    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 182
    iget-object p2, p0, Lio/polyvpn/WarpHttp;->body:Ljava/lang/String;

    invoke-virtual {p2, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p2

    array-length p2, p2

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 184
    :cond_0
    iget-object p2, p0, Lio/polyvpn/WarpHttp;->extraHeaders:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    if-lez p2, :cond_4

    .line 186
    :try_start_0
    new-instance p2, Lorg/json/JSONObject;

    iget-object v4, p0, Lio/polyvpn/WarpHttp;->extraHeaders:Ljava/lang/String;

    invoke-direct {p2, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 187
    invoke-virtual {p2}, Lorg/json/JSONObject;->keys()Ljava/util/Iterator;

    move-result-object v4

    .line 188
    :cond_1
    :goto_0
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-nez v5, :cond_2

    goto :goto_1

    .line 189
    :cond_2
    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    .line 190
    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v6

    invoke-static {v6}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v6

    .line 192
    invoke-virtual {v5, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v7

    if-nez v7, :cond_1

    invoke-virtual {v5, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v7

    if-nez v7, :cond_1

    invoke-virtual {v6, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v7

    if-nez v7, :cond_1

    invoke-virtual {v6, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v7

    if-eqz v7, :cond_3

    goto :goto_0

    .line 193
    :cond_3
    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v7, ": "

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 198
    :catchall_0
    :cond_4
    :goto_1
    invoke-virtual {v2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 199
    invoke-virtual {p1}, Ljava/net/Socket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p1

    .line 200
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/io/OutputStream;->write([B)V

    .line 201
    iget-object p2, p0, Lio/polyvpn/WarpHttp;->body:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    if-lez p2, :cond_5

    iget-object p2, p0, Lio/polyvpn/WarpHttp;->body:Ljava/lang/String;

    invoke-virtual {p2, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/io/OutputStream;->write([B)V

    .line 202
    :cond_5
    invoke-virtual {p1}, Ljava/io/OutputStream;->flush()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 10

    const/4 v0, 0x1

    const/4 v1, 0x0

    .line 71
    invoke-static {}, Lio/polyvpn/NetworkPolicy;->requiresTunnel()Z

    move-result v2

    :goto_0
    const-string v3, ""

    move v4, v1

    move v5, v4

    move-object v6, v3

    :goto_1
    const/4 v7, 0x2

    if-lt v4, v7, :cond_1

    move-object v0, v3

    move-object v3, v6

    goto :goto_4

    :cond_1
    if-eqz v2, :cond_2

    if-nez v4, :cond_3

    goto :goto_2

    :cond_2
    if-ne v4, v0, :cond_3

    :goto_2
    move v6, v0

    goto :goto_3

    :cond_3
    move v6, v1

    .line 79
    :goto_3
    :try_start_1
    invoke-direct {p0, v6}, Lio/polyvpn/WarpHttp;->doRequest(Z)[Ljava/lang/String;

    move-result-object v7

    .line 80
    aget-object v8, v7, v1

    invoke-static {v8}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    .line 81
    aget-object v0, v7, v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :goto_4
    if-nez v5, :cond_4

    .line 90
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_4

    const-string v3, "no connection"

    .line 91
    :cond_4
    invoke-direct {p0, v5, v0, v3}, Lio/polyvpn/WarpHttp;->reply(ILjava/lang/String;Ljava/lang/String;)V

    return-void

    :catchall_1
    move-exception v7

    .line 85
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v9

    invoke-static {v9}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v9

    invoke-direct {v8, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v9, ": "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v7}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v9

    if-nez v9, :cond_5

    move-object v7, v3

    goto :goto_5

    :cond_5
    invoke-virtual {v7}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v7

    :goto_5
    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 86
    invoke-virtual {v7}, Ljava/lang/String;->length()I

    move-result v8

    const/16 v9, 0xb4

    if-le v8, v9, :cond_6

    invoke-virtual {v7, v1, v9}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v7

    .line 87
    :cond_6
    new-instance v8, Ljava/lang/StringBuilder;

    const-string v9, "warp "

    invoke-direct {v8, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v9, p0, Lio/polyvpn/WarpHttp;->method:Ljava/lang/String;

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    if-eqz v6, :cond_7

    const-string v6, "vpn"

    goto :goto_6

    :cond_7
    const-string v6, "direct"

    :goto_6
    invoke-virtual {v8, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v8, " failed: "

    invoke-virtual {v6, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lio/polyvpn/VpnSvc;->log(Ljava/lang/String;)V

    add-int/lit8 v4, v4, 0x1

    move-object v6, v7

    goto/16 :goto_1
.end method
