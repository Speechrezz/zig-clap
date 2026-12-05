const builtin = @import("builtin");
const PluginConfig = @import("../../core/PluginConfig.zig");

pub fn Gui(comptime config: PluginConfig) type {
    switch (builtin.target.os.tag) {
        .windows => return @import("win32.zig").Gui(config),
        else => @compileError("Unsupported OS"),
    }
}
