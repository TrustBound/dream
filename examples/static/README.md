# Static File Serving Example

A complete example demonstrating Dream's static file controller with security, directory listing, and flexible configuration.

## What This Demonstrates

- **Wildcard routing** - Using `**filepath` to match any path depth
- **Extension filtering** - Using `*.{jpg,png,gif,svg}` in routes
- **Multiple static directories** - Different configs for different routes
- **Directory listing** - Auto-generated HTML directory indexes
- **Path traversal prevention** - Security built-in
- **MIME type detection** - Automatic content-type headers using marceau
- **Custom 404 handlers** - Controller-function based error handling

## Running the Example

### Start the server <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/start.sh#L3-L4"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
cd examples/static
make run
```

Server starts on `http://localhost:3000`

## Routes

### `/public/**filepath` - Main static directory
- **Config**: Directory listing enabled, index.html serving enabled
- **Root**: `./src/examples/static/public/`
- **Examples**:
  - `http://localhost:3000/public/` → serves `index.html`
  - `http://localhost:3000/public/styles.css` → serves CSS file
  - `http://localhost:3000/public/about/` → serves `about/index.html`
  - `http://localhost:3000/public/images/` → shows directory listing

### `/assets/**filepath` - Assets directory
- **Config**: No index.html serving, no directory listing
- **Root**: `./assets/`
- **Examples**:
  - `http://localhost:3000/assets/data.json` → serves JSON file

### `/images/**/*.{jpg,png,gif,svg}` - Extension-filtered images
- **Config**: Same as `/public` but route only matches image extensions
- **Root**: `./public/images/`
- **Examples**:
  - `http://localhost:3000/images/cat.svg` → serves SVG image
  - `http://localhost:3000/images/styles.css` → 404 (doesn't match pattern)

### `/custom/**filepath` - Custom 404 example
- **Config**: Custom HTML 404 page instead of default
- **Root**: `./src/examples/static/public/`
- **Examples**:
  - `http://localhost:3000/custom/missing.html` → custom 404 HTML

## Security Features

### Path Traversal Prevention

The static controller automatically blocks dangerous paths:

#### Send the requests <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme.sh#L3-L6"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
# All of these return 404
curl --path-as-is -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/public/../../../etc/passwd
curl --path-as-is -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/public/../../secrets
curl --path-as-is -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/public/.env
```

Each request gets a 404 status:

#### The status codes <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme_output.txt#L1-L3"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
404
404
404
```

How it works:
- Rejects any path containing `..`
- Rejects absolute paths (starting with `/`)
- Validates paths stay within the configured root directory

### No Execution

Static files are served as-is. No server-side execution. No code interpretation.

## File Structure

The files that the example serves are in `public/` (the main folder) and `assets/` (a second folder):

### List the files of public/ <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme.sh#L21"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
find public -type f | sort
```

### The files of public/ <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme_output.txt#L48-L56"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
public/about/index.html
public/images/cat.svg
public/images/logo.png
public/images/photo.jpg
public/index.html
public/sample.pdf
public/sample.ttf
public/script.js
public/styles.css
```

### List the source files and assets/ <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme.sh#L25"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
find src assets -type f | sort
```

### The source files and assets/ <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme_output.txt#L57-L61"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
assets/data.json
src/controllers/static_controller.gleam
src/main.gleam
src/router.gleam
src/services.gleam
```

- `src/controllers/static_controller.gleam`: one controller function for each route.
- The PNG, JPEG, TrueType font and PDF exercise binary downloads over HTTP/1.1 and HTTP/2.

## Using in Your Own App

Write a controller that calls `static.serve`. `get_param` gives the captured path, and `param.raw` is the path as the client sent it:

### Simple Setup: controller <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/src/controllers/static_controller.gleam#L14-L44"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Serve files from /public with directory listing
///
/// ```gleam
/// import controllers/static_controller.{handle_public}
///
/// pub fn handle_request(request, context, services) {
///   handle_public(request, context, services)
/// }
/// ```
pub fn handle_public(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config() |> set_directory_listing(),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}
```

Then send a wildcard route to the controller:

### Simple Setup: route <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/src/router.gleam#L20-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  // Multi-segment named wildcard: **filepath
  |> route(
    method: Get,
    path: "/public/**filepath",
    controller: handle_public,
    middleware: [],
  )
```

### With Configuration

Chain options onto `static.default_config()`. `set_directory_listing()` makes directory indexes (`serve_public` above uses it). `remove_index()` stops the automatic `index.html` (`serve_assets` uses it). `set_custom_404(handler)` sets the page for a missing file:

#### Custom 404 page <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/src/controllers/static_controller.gleam#L217-L253"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Serve with custom 404
///
/// ```gleam
/// import controllers/static_controller.{handle_with_custom_404}
///
/// pub fn handle_request(request, context, services) {
///   handle_with_custom_404(request, context, services)
/// }
/// ```
pub fn handle_with_custom_404(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config()
          |> set_custom_404(fn(_request, _context, _svc) {
            create_html_response(
              not_found,
              "<h1>Custom 404</h1><p>The requested file does not exist.</p>",
            )
          }),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}
```

### Extension Filtering

Use router patterns instead of controller logic. These routes match only image files:

#### Image routes <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/src/router.gleam#L57-L70"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  // Brace expansion extension: *.{ext1,ext2}
  |> route(
    method: Get,
    path: "/images/*.{jpg,png,gif,svg}",
    controller: handle_image_file,
    middleware: [],
  )
  // Multi-wildcard + extension in middle
  |> route(
    method: Get,
    path: "/photos/**/*.{jpg,png}",
    controller: handle_photo,
    middleware: [],
  )
```

## MIME Types

The controller automatically detects MIME types using the `marceau` library:

- `.html` → `text/html; charset=utf-8`
- `.css` → `text/css; charset=utf-8`
- `.js` → `application/javascript; charset=utf-8`
- `.json` → `application/json; charset=utf-8`
- `.jpg`, `.png`, `.svg`, etc. → appropriate image types
- Unknown → `application/octet-stream`

## Directory Listing

When enabled, generates a clean HTML page listing all files and subdirectories. Ask for the `images` folder:

### Ask for the folder <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme.sh#L8"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
curl http://localhost:3000/public/images/
```

The body of the page:

### The listing <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/static/test/integration/readme_output.txt#L18-L27"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```html
<body>
  <h1>Index of /public/images/</h1>
  <ul>
    <li><a href="../">../</a></li>
    <li><a href="cat.svg">cat.svg</a></li>
    <li><a href="logo.png">logo.png</a></li>
    <li><a href="photo.jpg">photo.jpg</a></li>
  </ul>
</body>
</html>
```

Directories show with trailing slash, files without.

## Notes

- **Binary files**: Currently only text files are fully supported (SVG, HTML, CSS, JS, JSON, etc.)
- Files larger than 256 KiB stream in 64 KiB blocks. The transport frames the body without a fixed length.
- **Caching**: Not implemented - every request reads from disk
- **Compression**: Not implemented - files served as-is

These limitations are intentional - the controller is designed to be simple and secure. For production static file serving, consider a CDN or reverse proxy (Nginx, Caddy, etc.).

