# HTTP Server example

An example of an HTTP server based on cpp-httplib. 
The CPPHTTPServer module contains an FFI interface to plain C wrappers
to cpp-httplib. Here we use those wrappers to create a blocking web
server.

## Building

The Smalltalk modules are loaded from source, so the only thing to build is
the native `httpserver` library in `modules/HTTP/CPPHTTPServer/lib`. It needs
CMake and OpenSSL (on macOS: `brew install cmake openssl`).

```
cd modules/HTTP/CPPHTTPServer/lib
./download-cpp-httplib.sh
cmake -B build -DOPENSSL_ROOT_DIR=$(brew --prefix openssl)   # drop the flag on Linux
cmake --build build
```

`HTTPServerLibrary` opens it as `./libhttpserver.dylib` (`.so` on Linux), so
copy it to the directory you run `egg` from, usually the repo root:

```
cp build/libhttpserver.dylib ../../../..
```

## Running

From the repo root:

```
./runtime/cpp/build/Darwin-arm64-Debug/egg Examples.HTTPServer
```

The server listens on port 8080 and blocks until stopped (Ctrl-C):

```
curl http://localhost:8080/egg/hello/you     # hello, you!
```

To see the status line and headers as well, use `-i`:

```
$ curl -i http://localhost:8080/egg/hello/world
HTTP/1.1 200 OK
Content-Type: text/html
Keep-Alive: timeout=5, max=100
Content-Length: 13

hello, world!
```

An optional extra argument changes the base path (default `/egg`).

