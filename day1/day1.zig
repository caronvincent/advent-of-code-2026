const std = @import("std");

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

    // The following works with the assumption that every line is a three digit number
    var map = std.AutoHashMap(u16, usize).init(allocator);
    var i: usize = 0;
    while (i < buffer.len) : (i += 4) {
        const parsed = try std.fmt.parseUnsigned(u16, buffer[i .. i + 3], 10);

        const entry = try map.getOrPutValue(parsed, 1);
        entry.value_ptr.* += 1;
        if (entry.value_ptr.* > 6) {
            std.debug.print("{d} {d}\n", .{entry.key_ptr.*, entry.value_ptr.*});
        }
    }

    var map_iterator = map.iterator();
    var entry = map_iterator.next();
    while (entry != null) : (entry = map_iterator.next()) {
        if (entry.?.value_ptr.* < 4) {
            std.debug.print("{d} {d}\n", .{entry.?.key_ptr.*, entry.?.value_ptr.*});
        }
    }
}