const std = @import("std");

fn r(char: u8) u8 {
    return switch (char) {
        'r' => 6,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => 0
    };
}
fn o(char: u8) u8 {
    return switch (char) {
        'r' => 5,
        'o' => 6,
        'y' => 1,
        'g' => 2,
        'b' => 3,
        'v' => 4,
        else => 0
    };
}
fn y(char: u8) u8 {
    return switch (char) {
        'r' => 4,
        'o' => 5,
        'y' => 6,
        'g' => 1,
        'b' => 2,
        'v' => 3,
        else => 0
    };
}
fn g(char: u8) u8 {
    return switch (char) {
        'r' => 3,
        'o' => 4,
        'y' => 5,
        'g' => 6,
        'b' => 1,
        'v' => 2,
        else => 0
    };
}
fn b(char: u8) u8 {
    return switch (char) {
        'r' => 2,
        'o' => 3,
        'y' => 4,
        'g' => 5,
        'b' => 6,
        'v' => 1,
        else => 0
    };
}
fn v(char: u8) u8 {
    return switch (char) {
        'r' => 1,
        'o' => 2,
        'y' => 3,
        'g' => 4,
        'b' => 5,
        'v' => 6,
        else => 0
    };
}

fn idx(char: u8) u8 {
    return switch (char) {
        'r' => 0,
        'v' => 1,
        'b' => 2,
        'g' => 3,
        'y' => 4,
        'o' => 5,
        else => unreachable
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var arg_iterator = try init.minimal.args.iterateAllocator(allocator);
    _ = arg_iterator.skip(); // Ignore filename
    const path_to_input = arg_iterator.next() orelse {
        try std.Io.File.stdout().writeStreamingAll(io, "usage: day2 input_file");
        return;
    };

    const input = try std.Io.Dir.cwd().openFile(io, path_to_input, .{});
    defer input.close(io);
    const buffer = try allocator.alloc(u8, try input.length(io));
    _ = try input.readPositionalAll(io, buffer, 0);

    var counts = [_]usize{ 0, 0, 0, 0, 0, 0 }; // rbvgyo
    var dist: usize = 0;
    var current: u8 = 'r';
    for (buffer) |char| {
        if (char < 'a' or char > 'z') continue;

        dist += switch (current) {
            'r' => r(char),
            'o' => o(char),
            'y' => y(char),
            'g' => g(char),
            'b' => b(char),
            'v' => v(char),
            else => 0
        };

        current = char;
        counts[idx(char)] += 1;
    }

    std.debug.print("{d}\n", .{dist});

    var max = counts[0] * 6;
    var transition: u8 = 6;
    for (1 .. 6) |i| {
        transition -= 1;

        if (counts[i] == 0) continue;

        max += transition + (counts[i] - 1) * 6;
        transition = 6;
    }

    std.debug.print("{d}\n", .{max});
}