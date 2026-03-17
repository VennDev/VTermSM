const std = @import("std");
const vtermsm = @import("vtermsm");

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    var prev = try vtermsm.utils.mem.readCpuTimes();

    while (true) {
        vtermsm.utils.string.clearScreen();

        const ram = try vtermsm.utils.mem.getMemoryUsage(allocator);

        std.debug.print("===== VTerm System Monitor =====\n\n", .{});

        // CPU
        std.debug.print("CPU: ", .{});
        const curr = try vtermsm.utils.mem.readCpuTimes();
        vtermsm.utils.draw.drawBar(vtermsm.utils.mem.cpuUsage(prev, curr));
        std.debug.print(" {d:.2}%\n", .{vtermsm.utils.mem.cpuUsage(prev, curr)});
        prev = curr;

        // RAM
        std.debug.print("RAM: ", .{});
        vtermsm.utils.draw.drawBar(ram);
        std.debug.print(" {d:.2}%\n", .{ram});

        std.Thread.sleep(500 * std.time.ns_per_ms);
    }
}
