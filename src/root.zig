const std = @import("std");

fn countDigits(comptime T: type, x: T) usize {
    // Check if its a integer type (i32, i64, u32, etc)
    comptime {
        switch (@typeInfo(T)) {
            .int => {},
            else => @compileError("Only integer types allowed"),
        }
    }

    return switch (x) {
        1...9 => 1,
        10...99 => 2,
        100...999 => 3,
        1000...9999 => 4,
        10_000...99_999 => 5,
        100_000...999_999 => 6,
        1_000_000...9_999_999 => 7,
        10_000_000...99_999_999 => 8,
        100_000_000...999_999_999 => 9,
        1000_000_000...9999_999_999 => 10,
        10_000_000_000...99_999_999_999 => 11,
        100_000_000_000...999_999_999_999 => 12,
        else => 13,
    };
}

fn multiplyBigNumxUsize(allocator: std.mem.Allocator, digits: []const u4, factor: usize) ![]u4 {
    // Skip multiplication by 0
    if (std.mem.eql(u4, digits, &.{0}) or factor == 0) {
        const result = try allocator.alloc(u4, 1);
        result[0] = 0;

        return result;
    }

    const factorDigits = countDigits(usize, factor);

    // Product result will never have more digits than the sum of
    // the digits of its factors
    var result = try allocator.alloc(u4, factorDigits + digits.len);
    // Index cannot be usize so we can interate all the way down up to 0
    // when it reaches 0 (index -= 1) executes and it goes -1 so it'd overflow
    var index: isize = @intCast(result.len - 1);

    // Every digit has to be set to 0
    // this chills the impl
    @memset(result, 0);

    // Keep record of the last multiplication carry
    var carry: usize = 0;

    while (index >= 0) : (index -= 1) {
        // If we haven't run out of digits
        // then we multiply it by its factor and sum the last carry
        if (index >= factorDigits) {
            const digitIndex = @as(usize, @intCast(index)) - factorDigits;
            const product = factor * digits[digitIndex] + carry;
            const units: u4 = @intCast(product % 10);

            // @intCast is needed as index is isize
            // indexes are usize tho its always a safe casting
            result[@intCast(index)] = units;
            carry = @intCast(@divTrunc(product, 10));

            continue;
        }

        // Put the resting carry for the resting result digits
        if (carry > 9) {
            // @intCast is needed as carry is usize
            // but the digits are u4
            result[@intCast(index)] = @intCast(carry % 10);
            carry /= 10;

            continue;
        }

        result[@intCast(index)] = @intCast(carry);
        carry = 0;
    }

    // Remove left-0s
    if (result[0] == 0) {
        std.mem.copyForwards(u4, result, result[1..]);
        result = try allocator.realloc(result, result.len - 1);
    }

    return result;
}

pub fn bigIntegersFactorial(allocator: std.mem.Allocator, x: usize) !?[]const u4 {
    var factorial = try allocator.alloc(u4, 2);
    @memset(factorial, 1);

    if (x < 0) return null;
    if (x == 0 or x == 1) return factorial;

    for (2..x + 1) |num| {
        const temp = factorial;
        defer allocator.free(temp);

        factorial = try multiplyBigNumxUsize(allocator, factorial, num);
    }

    return factorial;
}
