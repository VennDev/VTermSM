const std = @import("std");
const string = @import("string.zig");

pub fn getMemoryUsage(allocator: std.mem.Allocator) !f32 {
    const file = try std.fs.openFileAbsolute("/proc/meminfo", .{});
    defer file.close();

    const content = try file.readToEndAlloc(allocator, 4096);
    defer allocator.free(content);

    var total: f32 = 0;
    var available: f32 = 0;

    var it = std.mem.splitScalar(u8, content, '\n');

    while (it.next()) |line| {
        if (std.mem.startsWith(u8, line, "MemTotal")) {
            total = try string.parseNumber(line);
        }

        if (std.mem.startsWith(u8, line, "MemAvailable")) {
            available = try string.parseNumber(line);
        }
    }

    return (total - available) / total * 100;
}

pub const CpuTimes = struct {
    user: u64,
    nice: u64,
    system: u64,
    idle: u64,
    iowait: u64,
    irq: u64,
    softirq: u64,
    steal: u64,
};

pub fn readCpuTimes() !CpuTimes {
    const file = try std.fs.openFileAbsolute("/proc/stat", .{});
    defer file.close();

    var buf: [512]u8 = undefined;
    const len = try file.readAll(&buf);

    const content = buf[0..len];

    var lines = std.mem.splitScalar(u8, content, '\n');
    const line = lines.next().?;

    var it = std.mem.tokenizeScalar(u8, line, ' ');
    _ = it.next(); // skip "cpu"

    return CpuTimes{
        .user = try std.fmt.parseInt(u64, it.next().?, 10),
        .nice = try std.fmt.parseInt(u64, it.next().?, 10),
        .system = try std.fmt.parseInt(u64, it.next().?, 10),
        .idle = try std.fmt.parseInt(u64, it.next().?, 10),
        .iowait = try std.fmt.parseInt(u64, it.next().?, 10),
        .irq = try std.fmt.parseInt(u64, it.next().?, 10),
        .softirq = try std.fmt.parseInt(u64, it.next().?, 10),
        .steal = try std.fmt.parseInt(u64, it.next().?, 10),
    };
}

pub fn cpuUsage(prev: CpuTimes, curr: CpuTimes) f32 {
    const prev_idle = prev.idle + prev.iowait;
    const curr_idle = curr.idle + curr.iowait;

    const prev_total =
        prev.user + prev.nice + prev.system + prev_idle +
        prev.irq + prev.softirq + prev.steal;

    const curr_total =
        curr.user + curr.nice + curr.system + curr_idle +
        curr.irq + curr.softirq + curr.steal;

    const delta_total = curr_total - prev_total;
    const delta_idle = curr_idle - prev_idle;

    return (@as(f32, @floatFromInt(delta_total - delta_idle)) /
        @as(f32, @floatFromInt(delta_total))) * 100;
}
