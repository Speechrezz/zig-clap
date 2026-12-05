const std = @import("std");
const builtin = @import("builtin");
const c = @import("c");
const Config = @import("Config.zig");
const Webview = @import("../core/webview/Webview.zig");

pub fn ClapGui(comptime config: Config) type {
    return struct {
        pub const default_width = 800;
        pub const default_height = 600;

        allocator: std.mem.Allocator,
        io: std.Io,
        host: *const c.clap_host_t,
        processor: *config.PluginProcessor,
        webview: *Webview,

        width: u32 = default_width,
        height: u32 = default_height,

        // gui: config.PluginGui,

        pub fn init(
            self: *@This(),
            allocator: std.mem.Allocator,
            io: std.Io,
            host: *const c.clap_host_t,
            processor: *config.PluginProcessor,
            webview: *Webview,
        ) void {
            self.* = .{
                .allocator = allocator,
                .io = io,
                .host = host,
                .processor = processor,
                .webview = webview,
            };
        }

        pub fn deinit(self: *@This()) void {
            _ = self;
            // TODO:
        }

        pub fn checkForParamChanges(self: *@This()) void {
            for (self.processor.params.erased) |param| {
                if (param.consumeDirtyFromAudio()) {
                    // TODO: Redraw param
                }
            }
        }

        pub fn getSize(self: *const @This()) struct { u32, u32 } {
            return .{ self.width, self.height };
        }
    };
}
