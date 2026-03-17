const std = @import("std");

pub fn parseNumber(line: []const u8) !f32 {
    var parts = std.mem.tokenizeScalar(u8, line, ' ');
    _ = parts.next();
    while (parts.next()) |p| {
        if (p.len > 0) {
            return try std.fmt.parseFloat(f32, p);
        }
    }
    return error.InvalidFormat;
}

pub fn clearScreen() void {
    std.debug.print("\x1b[2J\x1b[H", .{});
}
