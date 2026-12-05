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
    var set = std.AutoHashMap(usize, void).init(allocator);

    for (buttons) |b1| {
        for (buttons) |b2| {
            for (buttons) |b3| {
                var acc: usize = try interpret(0, b1, null);
                acc = try interpret(acc, b2, null);
                acc = try interpret(acc, b3, null);
                _ = try set.getOrPut(acc);
            }

            var acc = try interpret(0, b1, null);
            acc = try interpret(acc, b2, null);
            _ = try set.getOrPut(acc);
        }

        _ = try set.getOrPut(try interpret(0, b1, null));
    }

    var totals: usize = 0;
    var ki = set.keyIterator();
    var number = ki.next();
    while (number != null) : (number = ki.next()) {
        totals += number.?.*;
    }

    return totals;
}

fn explore(acc: usize, set: *std.AutoHashMap(usize, void)) !void {
    for (buttons) |b| {
        const next = try interpret(acc, b, 10000);
        if (set.get(next) == null) {
            try set.put(next, {});
            try explore(next, set);
        }
    }
}

fn sumAnyDepthUnder10k(allocator: std.mem.Allocator) !usize {
    var set = std.AutoHashMap(usize, void).init(allocator);
    try explore(0, &set);

    var totals: usize = 0;
    var ki = set.keyIterator();
    var number = ki.next();
    while (number != null) : (number = ki.next()) {
        totals += number.?.*;
    }

    return totals;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    op_buffer = try allocator.alloc(u8, 64);

    std.debug.print("{d}\n", .{try sumInAtMost3Presses(allocator)});
    std.debug.print("{d}", .{try sumAnyDepthUnder10k(allocator)});
}