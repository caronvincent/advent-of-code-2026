const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day2 = b.addExecutable(.{
        .name = "day2",
        .root_module = b.createModule(.{
            .root_source_file = b.path("day2.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(day2);
}
