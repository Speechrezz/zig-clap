const std = @import("std");
const windows = std.os.windows;
const c = @import("c");
const PluginConfig = @import("../../core/PluginConfig.zig");
const WebviewInstance = @import("../../core/webview/WebviewInstance.zig");

fn getXFromLParam(lparam: c.LPARAM) i32 {
    const raw: usize = @bitCast(lparam);
    const value: u16 = @truncate(raw);
    return @as(i16, @bitCast(value));
}
fn getYFromLParam(lparam: c.LPARAM) i32 {
    const raw: usize = @bitCast(lparam);
    const value: u16 = @truncate(raw >> 16);
    return @as(i16, @bitCast(value));
}

pub fn Gui(comptime config: PluginConfig) type {
    const ClapGui = @import("../clap_gui.zig").ClapGui(config);

    return struct {
        pub const API = c.CLAP_WINDOW_API_WIN32;

        window: ?windows.HWND = null,

        gui: ClapGui = undefined,

        webview: WebviewInstance = undefined,

        const timer_id = 1;
        const timer_interval_ms = 16;

        pub fn create(
            allocator: std.mem.Allocator,
            io: std.Io,
            host: *const c.clap_host_t,
            processor: *config.PluginProcessor,
        ) !*@This() {
            const self = try allocator.create(@This());
            self.* = .{};

            const width: i32 = ClapGui.default_width;
            const height: i32 = ClapGui.default_height;

            // Register the window class. I believe that Windows will automatically keep track
            // if this class is already registered and will prevent duplicates for us.
            var window_class = std.mem.zeroes(c.WNDCLASSA);
            window_class.lpfnWndProc = &windowsCallback;
            window_class.cbWndExtra = @sizeOf(*@This());
            window_class.lpszClassName = config.descriptor.id;
            window_class.hCursor = c.LoadCursorA(null, 32512); // c.IDC_ARROW
            window_class.style = c.CS_DBLCLKS;
            _ = c.RegisterClassA(&window_class);

            self.window = @ptrCast(c.CreateWindowA(
                config.descriptor.id,
                config.descriptor.name,
                c.WS_CHILDWINDOW | c.WS_CLIPSIBLINGS,
                c.CW_USEDEFAULT,
                0,
                width,
                height,
                c.GetDesktopWindow(),
                null,
                null,
                null,
            ));

            self.webview = try .init(self.window);
            try self.gui.init(
                allocator,
                io,
                host,
                processor,
                self.webview.getWebview(),
            );

            _ = c.SetWindowLongPtrA(@ptrCast(self.window), 0, @intCast(@intFromPtr(self)));

            // Start timer
            _ = c.SetTimer(
                @ptrCast(self.window),
                timer_id,
                timer_interval_ms,
                null,
            );

            return self;
        }

        pub fn destroy(self: *@This(), allocator: std.mem.Allocator) void {
            _ = c.KillTimer(@ptrCast(self.window), timer_id);
            _ = c.DestroyWindow(@ptrCast(self.window));

            self.webview.deinit();
            self.gui.deinit();

            // I believe `UnregisterClassA` will only succeed if all windows have already been closed,
            // so no need to track number of open windows, just unregister every time.
            _ = c.UnregisterClassA(config.descriptor.id, null);

            allocator.destroy(self);
        }

        pub fn setParent(self: *@This(), parent: *const c.clap_window_t) void {
            _ = c.SetParent(
                self.window,
                @ptrCast(parent.unnamed_0.win32),
            );
        }

        pub fn setVisible(self: *@This(), is_visible: bool) void {
            // Hard code the enum values lol
            _ = c.ShowWindow(
                @ptrCast(self.window),
                if (is_visible) 5 else 0,
            );

            if (is_visible) {
                self.webview.resize(self.window);
            }
        }

        fn windowsCallback(window: c.HWND, message: c.UINT, w_param: c.WPARAM, l_param: c.LPARAM) callconv(.winapi) c.LRESULT {
            const ptr: usize = @intCast(c.GetWindowLongPtrA(window, 0));
            const self_maybe: ?*@This() = @ptrFromInt(ptr);
            if (self_maybe == null) {
                return c.DefWindowProcA(window, message, w_param, l_param);
            }

            const self = self_maybe.?;
            const width, const height = self.gui.getSize();
            _ = width;
            _ = height;

            switch (message) {
                c.WM_TIMER => {
                    if (w_param == timer_id) {
                        self.timerCallback();
                    }
                },
                c.WM_SIZE => {
                    self.webview.resize(window);
                },
                else => {
                    return c.DefWindowProcA(window, message, w_param, l_param);
                },
            }

            return 0;
        }

        pub fn timerCallback(self: *@This()) void {
            self.gui.checkForParamChanges();
        }
    };
}
