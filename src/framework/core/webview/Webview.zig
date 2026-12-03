const std = @import("std");
const c = @import("c");

handle: c.webview_t,

pub fn init(parent: ?*anyopaque) !@This() {
    const view = c.webview_create(1, parent);

    if (view == null)
        return error.WebViewCreationFailed;

    const result = c.webview_set_html(
        view,
        "<html style=\"background-color: white;\"><body><h1>Hello from Zig!</h1></body></html>",
    );

    if (result != c.WEBVIEW_ERROR_OK) {
        _ = c.webview_destroy(view);
        return error.WebViewNavigationFailed;
    }

    return .{
        .handle = view,
    };
}

pub fn deinit(self: *@This()) void {
    _ = c.webview_destroy(self.handle);
}

pub fn resize(self: *@This(), parent: ?*anyopaque) void {
    const widget = c.webview_get_native_handle(
        self.handle,
        c.WEBVIEW_NATIVE_HANDLE_KIND_UI_WIDGET,
    );

    if (widget == null) return;

    var rect: c.RECT = undefined;
    if (c.GetClientRect(parent, &rect) == 0) return;

    _ = c.SetWindowPos(
        @ptrCast(widget),
        null,
        0,
        0,
        rect.right - rect.left,
        rect.bottom - rect.top,
        c.SWP_NOZORDER | c.SWP_NOACTIVATE,
    );
}
