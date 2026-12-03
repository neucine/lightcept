import .engine.develop.exposure;
import .engine.pipeline.shadow_output_route;
import .engine.render.output_transform;

fn no_cancel(context: usize): bool {
    return false;
}

fn neutral_exposure(): exposure.ExposureAsset {
    return {
        version: exposure.algorithm_version,
        ev: 0.0
    };
}

test "shadow output route reproduces fixed output bytes at neutral exposure" {
    const input: [18]f32 = [0.0, 0.0, 0.0,
        0.18, 0.18, 0.18, 1.0, 1.0, 1.0,
        1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0
    ];
    var exposed: [18]f32 = [9.0] ** 18;
    var linear: [18]f32 = [9.0] ** 18;
    var clipped: [18]f32 = [9.0] ** 18;
    var encoded: [18]f32 = [9.0] ** 18;
    var shadow: [18]u16 = [9] ** 18;
    var fixed: [18]u16 = [9] ** 18;
    assert(shadow_output_route.render_rgb16(input[0..], 6, 1,
        neutral_exposure(), exposed[0..], linear[0..], clipped[0..],
        encoded[0..], shadow[0..], no_cancel, 0
    ) == 0);
    assert(output_transform.rgb16(input[0..], 6, 1,
        fixed[0..], no_cancel, 0
    ) == 0);
    var index: usize = 0;
    while index < 18 {
        assert(shadow[index] == fixed[index]);
        index = index + 1;
    }
}

test "shadow output route matches fixed output after a composed exposure" {
    const input: [12]f32 = [0.0, 0.0, 0.0, 0.18, 0.18, 0.18,
        1.0, 0.0, 0.0, 0.0, 1.0, 0.0
    ];
    const asset: exposure.ExposureAsset = {
        version: exposure.algorithm_version,
        ev: 1.0
    };
    var exposed: [12]f32 = [9.0] ** 12;
    var linear: [12]f32 = [9.0] ** 12;
    var clipped: [12]f32 = [9.0] ** 12;
    var encoded: [12]f32 = [9.0] ** 12;
    var shadow: [12]u16 = [9] ** 12;
    var fixed_exposed: [12]f32 = [9.0] ** 12;
    var fixed: [12]u16 = [9] ** 12;
    assert(exposure.apply_image(input[0..], 4, 1, asset,
        fixed_exposed[0..], no_cancel, 0
    ) == 0);
    assert(shadow_output_route.render_rgb16(input[0..], 4, 1, asset,
        exposed[0..], linear[0..], clipped[0..], encoded[0..],
        shadow[0..], no_cancel, 0
    ) == 0);
    assert(output_transform.rgb16(fixed_exposed[0..], 4, 1,
        fixed[0..], no_cancel, 0
    ) == 0);
    var index: usize = 0;
    while index < 12 {
        assert(shadow[index] == fixed[index]);
        index = index + 1;
    }
}
