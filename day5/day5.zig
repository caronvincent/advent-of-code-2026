const std = @import("std");

const buttons = [_][]const u8{"[/3]", "[*9]", "[1->9]", "[*6]", "[bksp]", "[oct]", "[3]", "[0->9]", "[6]"};
var op_buffer: []u8 = undefined;

fn div(acc: usize, den: comptime_int) usize {
    return @divFloor(acc, den);
}

fn mul(acc: usize, fact: comptime_int) usize {
    return acc * fact;
}

fn substitute (acc: usize, a: comptime_int, b: comptime_int) !usize {
    const to_string = try std.mem.print(op_buffer, "{d}", .{acc});
    for (to_string, 0..) |char, i| {
        if (char == a) to_string[i] = b;
    }
    return try std.fmt.parseUnsigned(usize, to_string, 10);
}

fn oct(acc: usize) !usize {
    return try std.fmt.parseUnsigned(
        usize,
        try std.mem.print(op_buffer, "{o}", .{acc}),
        10
    );
}

fn append(acc: usize, digit: comptime_int) usize {
    return acc * 10 + digit;
}

fn interpret(acc: usize, op: []const u8, clamp: ?comptime_int) !usize {
    const eql = std.mem.eql;

    const max = clamp orelse std.math.maxInt(usize);
    var result: usize = undefined;

    if (eql(u8, op, "[/3]")) result = div(acc, 3)
    else if (eql(u8, op, "[*9]")) result = mul(acc, 9)
    else if (eql(u8, op, "[1->9]")) result = try substitute(acc, '1', '9')
    else if (eql(u8, op, "[*6]")) result = mul(acc, 6)
    else if (eql(u8, op, "[bksp]")) result = div(acc, 10)
    else if (eql(u8, op, "[oct]")) result = try oct(acc)
    else if (eql(u8, op, "[3]")) result = append(acc, 3)
    else if (eql(u8, op, "[0->9]")) result = try substitute(acc, '0', '9')
    else if (eql(u8, op, "[6]")) result = append(acc, 6)
    else return error.Unknown;

    if (result >= max) return acc;
    return result;
}

fn sumInAtMost3Presses(allocator: std.mem.Allocator) !usize {
    var totals_set = try std.ArrayList(usize).initCapacity(allocator, 128);

    for (buttons) |b1| {
        for (buttons) |b2| {
            for (buttons) |b3| {
                var acc: usize = 0;
                acc = try interpret(acc, b1, null);
                acc = try interpret(acc, b2, null);
                acc = try interpret(acc, b3, null);

                if (std.mem.findScalar(usize, totals_set.items, acc) == null) {
                    try totals_set.append(allocator, acc);
                }
            }

            var acc: usize = 0;
            acc = try interpret(acc, b1, null);
            acc = try interpret(acc, b2, null);

            if (std.mem.findScalar(usize, totals_set.items, acc) == null) {
                try totals_set.append(allocator, acc);
            }
        }

        var acc: usize = 0;
        acc = try interpret(acc, b1, null);

        if (std.mem.findScalar(usize, totals_set.items, acc) == null) {
            try totals_set.append(allocator, acc);
        }
    }

    var totals: usize = 0;
    for (totals_set.items) |n| totals += n;

    return totals;
}

fn explore(acc: usize, totals_set: *std.ArrayList(usize), allocator: std.mem.Allocator) !void {
    for (buttons) |b| {
        const next = try interpret(acc, b, 10000);
        if (std.mem.findScalar(usize, totals_set.items, next) == null) {
            try totals_set.append(allocator, next);
            try explore(next, totals_set, allocator);
        }
    }
}

fn sumAnyDepthUnder10k(allocator: std.mem.Allocator) !usize {
    var totals_set = try std.ArrayList(usize).initCapacity(allocator, 16384);
    const acc: usize = 0;

    try explore(acc, &totals_set, allocator);

    var totals: usize = 0;
    for (totals_set.items) |n| totals += n;

    return totals;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    op_buffer = try allocator.alloc(u8, 64);

    std.debug.print("{d}\n", .{try sumInAtMost3Presses(allocator)});
    std.debug.print("{d}", .{try sumAnyDepthUnder10k(allocator)});
}