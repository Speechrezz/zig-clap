// Exposes API to control the contents of the webview

const std = @import("std");
const c = @import("c");

pub const Error = error{
    WebViewNavigationFailed,
};

handle: c.webview_t,

pub fn init(handle: c.webview_t) @This() {
    return .{
        .handle = handle,
    };
}

pub fn setHtml(self: *@This(), html: [:0]const u8) !void {
    const result = c.webview_set_html(self.handle, html);

    if (result != c.WEBVIEW_ERROR_OK) {
        return Error.WebViewNavigationFailed;
    }
}
