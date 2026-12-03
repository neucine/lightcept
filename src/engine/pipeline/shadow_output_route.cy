import .engine.develop.exposure;
import .engine.color.working_to_linear_srgb;
import .engine.color.srgb_clip;
import .engine.color.srgb_transfer;
import .engine.render.output_quantize;

// Experimental composition path. It is not used by a production renderer.
// Input is scene-linear Rec.2020/D65 f32 RGB. The exposed, linear-sRGB,
// clipped, and encoded buffers are disjoint caller-owned scratch storage.
// Output is interleaved RGB16. The return value is the first nonzero status
// from the composed kernels; 0 means every stage succeeded.
pub const route_version: u32 = 1;

pub fn render_rgb16(input: []const f32, width: usize, height: usize,
    asset: exposure.ExposureAsset,
    exposed: []f32, linear: []f32, clipped: []f32,
    encoded: []f32, output: []u16,
    cancelled: fn (usize): bool, context: usize
): u32 {
    var status = exposure.apply_image(input, width, height, asset,
        exposed, cancelled, context
    );
    if status != 0 {
        return status;
    }
    status = working_to_linear_srgb.apply(exposed[..], width, height,
        linear, cancelled, context
    );
    if status != 0 {
        return status;
    }
    status = srgb_clip.apply(linear[..], width, height,
        clipped, cancelled, context
    );
    if status != 0 {
        return status;
    }
    status = srgb_transfer.apply(clipped[..], width, height,
        encoded, cancelled, context
    );
    if status != 0 {
        return status;
    }
    return output_quantize.apply16(encoded[..], width, height,
        output, cancelled, context
    );
}
