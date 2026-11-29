const std = @import("std");
const c = @import("c");

host: *const c.clap_host_t,

pub fn init(host: *const c.clap_host_t) @This() {
    return .{
        .host = host,
    };
}

/// Call from main thread when parameter has been changed from GUI
pub fn requestFlushParams(self: *const @This()) bool {
    const host_params_maybe: ?*const c.clap_host_params_t = @ptrCast(@alignCast(self.host.get_extension.?(self.host, &c.CLAP_EXT_PARAMS)));

    if (host_params_maybe) |host_params| {
        if (host_params.request_flush) |request_flush| {
            request_flush(self.host);
            return true;
        }
    }

    return false;
}
