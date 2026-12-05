const std = @import("std");
const framework = @import("framework");
const PluginProcessor = @import("PluginProcessor.zig");
const Webview = framework.core.Webview;

const html = @embedFile("test.html");

processor: *PluginProcessor,
webview: *Webview,

pub fn init(
    self: *@This(),
    gpa: std.mem.Allocator,
    io: std.Io,
    processor: *PluginProcessor,
    webview: *Webview,
) !void {
    _ = gpa;
    _ = io;

    self.* = .{
        .processor = processor,
        .webview = webview,
    };

    try self.webview.setHtml(html);
}

pub fn deinit(self: *@This(), _: std.mem.Allocator) void {
    _ = self;
}
