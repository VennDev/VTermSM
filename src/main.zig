const std = @import("std");
const lib = @import("lib.zig");

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    var prev = try lib.utils.mem.readCpuTimes();

    while (true) {
        lib.utils.string.clearScreen();

        const ram = try lib.utils.mem.getMemoryUsage(allocator);

        std.debug.print("===== VTerm System Monitor =====\n\n", .{});

        // CPU
        std.debug.print("CPU: ", .{});
        const curr = try lib.utils.mem.readCpuTimes();
        lib.utils.draw.drawBar(lib.utils.mem.cpuUsage(prev, curr));
        std.debug.print(" {d:.2}%\n", .{lib.utils.mem.cpuUsage(prev, curr)});
        prev = curr;

        // RAM
        std.debug.print("RAM: ", .{});
        lib.utils.draw.drawBar(ram);
        std.debug.print(" {d:.2}%\n", .{ram});

        std.Thread.sleep(500 * std.time.ns_per_ms);
    }
}
