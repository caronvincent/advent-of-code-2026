const std = @import("std");

fn countGridAlignedSquares(buffer: []u8) usize {
    const LINE_LENGTH: usize = for (buffer, 0..) |char, i| {
        if (char == '\n') {
            break i + 1;
        }
    } else 0;

    var count: usize = 0;

    var x: usize = 0;
    for (buffer, 0..) |char, i| {
        if (char == '\n') {
            x = 0;
            continue;
        }
        if (char != '#') {
            x += 1;
            continue;
        }

        var side: usize = 1;
        for (buffer[i+1..]) |subchar| {
            if (subchar == '\n') break;
            if (subchar != '#') {
                side += 1;
                continue;
            }

            const y = i + LINE_LENGTH * side;
            if (y > buffer.len) {
                side += 1;
                continue;
            }
            if (buffer[y] != '#') {
                side += 1;
                continue;
            }

            const yx = i + LINE_LENGTH * side + side;
            if (yx > buffer.len) {
                side += 1;
                continue;
            }
            if (buffer[yx] != '#') {
                side += 1;
                continue;
            }

            count += 1;
            side += 1;
        }

        x += 1;
    }

    return count;
}

fn countRotatableSquares(buffer: []u8) usize {
    const LINE_LENGTH: usize = for (buffer, 0..) |char, i| {
        if (char == '\n') {
            break i + 1;
        }
    } else 0;

    var count: usize = 0;

    var x: usize = 0;
    var y: usize = 0;
    for (buffer, 0..) |char, i| {
        if (char == '\n') {
            x = 0;
            y += 1;
            continue;
        }
        if (char != '#') {
            x += 1;
            continue;
        }

        var j = i + 1;
        var x_offset: usize = 1;
        var y_offset: usize = 0;
        while (j < buffer.len) {
            if (buffer[j] == '\n') {
                j += x + 2;
                x_offset = 1;
                y_offset += 1;

                if (y_offset > x) break;

                continue;
            }
            if (buffer[j] != '#') {
                x_offset += 1;
                j += 1;
                continue;
            }

            const tree3_x = x - y_offset;
            const tree3_y = y + x_offset;
            const tree3_abs = tree3_x + tree3_y * LINE_LENGTH;
            if (tree3_abs >= buffer.len or buffer[tree3_abs] != '#') {
                x_offset += 1;
                j += 1;
                continue;
            }

            const tree4_abs = tree3_abs + x_offset + y_offset * LINE_LENGTH;
            if (tree4_abs >= buffer.len or buffer[tree4_abs] != '#') {
                x_offset += 1;
                j += 1;
                continue;
            }

            x_offset += 1;
            j += 1;
            count += 1;
        }

        x += 1;
    }

    return count;
}


pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var arg_iterator = try init.minimal.args.iterateAllocator(allocator);
    _ = arg_iterator.skip(); // Ignore filename
    const path_to_input = arg_iterator.next() orelse {
        try std.Io.File.stdout().writeStreamingAll(io, "usage: day1 input_file");
        return;
    };

    const input = try std.Io.Dir.cwd().openFile(io, path_to_input, .{});
    defer input.close(io);
    const buffer = try allocator.alloc(u8, try input.length(io));
    _ = try input.readPositionalAll(io, buffer, 0);

    std.debug.print("{d}\n", .{countGridAlignedSquares(buffer)});
    std.debug.print("{d}", .{countRotatableSquares(buffer)});
}