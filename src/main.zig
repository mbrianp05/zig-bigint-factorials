const std = @import("std");
const root = @import("root.zig");

fn printResult(n: usize, result: []const u4, benchmark: f128) void {
    for (result, 0..) |digit, index| {
        std.debug.print("{d}", .{digit});

        if ((result.len - index - 1) % 3 == 0) std.debug.print(" ", .{});
    }

    std.debug.print("\n\n{d}! took it {d} seconds\t\tDigits: {d}\t\tMemory: {d} bytes", .{ n, benchmark, result.len, result.len * 4 / 8 });
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();

    const allocator = gpa.allocator();
    const n = 1000;

    var average: f128 = 0;

    for (0..200) |_| {
        // BENCHMARK
        const start = std.time.nanoTimestamp();
        const factorial = try root.bigIntegersFactorial(allocator, n);
        const end = std.time.nanoTimestamp();

        if (factorial) |result| {
            defer allocator.free(result);

            const elapsed = end - start;
            const elapsedInSeconds = @as(f128, @floatFromInt(elapsed)) / @as(f128, @floatFromInt(std.time.ns_per_s));

            average += elapsedInSeconds;
            average /= 2;

            // printResult(n, result, elapsedInSeconds);
        }
    }

    std.debug.print("Average run benchmark: {d}", .{average});
}
