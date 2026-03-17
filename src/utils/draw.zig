const std = @import("std");

pub fn drawBar(percent: f32) void {
    const width = 20;
    const filled = @as(usize, @intFromFloat(percent / 100 * width));

    var i: usize = 0;
    while (i < width) : (i += 1) {
        if (i < filled) {
            std.debug.print("█", .{});
        } else {
            std.debug.print("░", .{});
        }
    }
}
