const std = @import("std");
const c = @import("c");
const logging = @import("../../logging/logging.zig");

handle: c.webview_t,

pub fn init(parent: ?*anyopaque) !@This() {
    const view = c.webview_create(1, parent);

    const window = c.webview_get_native_handle(
        view,
        c.WEBVIEW_NATIVE_HANDLE_KIND_UI_WINDOW,
    );

    const widget = c.webview_get_native_handle(
        view,
        c.WEBVIEW_NATIVE_HANDLE_KIND_UI_WIDGET,
    );

    logging.debugPrint("parent={?}\n", .{parent});
    logging.debugPrint("window={?}\n", .{window});
    logging.debugPrint("widget={?}\n", .{widget});
    const widget_hwnd: c.HWND = @ptrCast(widget);

    logging.debugPrint(
        "Widget is HWND: {}\n",
        .{c.IsWindow(widget_hwnd) != 0},
    );

    if (c.IsWindow(widget_hwnd) != 0) {
        var rect: c.RECT = undefined;
        _ = c.GetWindowRect(widget_hwnd, &rect);

        logging.debugPrint(
            "Widget size: {} x {}\n",
            .{
                rect.right - rect.left,
                rect.bottom - rect.top,
            },
        );

        logging.debugPrint(
            "Widget visible: {}\n",
            .{c.IsWindowVisible(widget_hwnd) != 0},
        );

        logging.debugPrint(
            "Widget parent: {?}\n",
            .{c.GetParent(widget_hwnd)},
        );
    }

    if (view == null)
        return error.WebViewCreationFailed;

    _ = c.webview_set_size(
        view,
        300,
        200,
        c.WEBVIEW_HINT_NONE,
    );

    const result = c.webview_set_html(
        view,
        "<html><body><h1>Hello from Zig!</h1></body></html>",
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

    logging.debugPrint("resize: {}\n", .{rect});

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
