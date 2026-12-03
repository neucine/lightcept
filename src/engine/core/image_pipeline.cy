// Shared vocabulary for the canonical RAW image pipeline.
//
// A pipeline position names the boundary immediately after a processing step.
// An image domain names the sample contract carried across that boundary.
// Existing ImageDomain numeric values are part of the serialized stage
// contract, so their codes must remain stable.

pub enum PipelinePosition: u32 {
    source_input = 1,
    decode = 2,
    mosaic_normalization = 3,
    demosaic = 4,
    camera_characterization = 5,
    scene_develop = 6,
    view_transform = 7,
    output_transform = 8,
}

pub enum ImageDomain: u32 {
    sensor_codes_u16 = 1,
    linear_cfa_mosaic_f32 = 2,
    camera_linear_rgb_f32 = 3,
    scene_linear_rgb_f32 = 4,
    view_referred_rgb_f32 = 5,
    output_ready = 6,
    linear_srgb_f32 = 7,
    encoded_srgb_f32 = 8,
    output_rgb8 = 9,
    output_rgb16 = 10,
}

pub fn valid_domain_code(domain: u32): bool {
    return domain >= 1 and domain <= 10;
}

pub fn valid_position_code(position: u32): bool {
    return position >= 1 and position <= 8;
}

// Boundary where a domain is introduced. A domain may remain valid through
// later positions, so the catalog checks the direction of an input/output
// pair rather than treating this as a one-to-one placement rule.
pub fn position_for_domain(domain: ImageDomain): PipelinePosition {
    if domain == ImageDomain.sensor_codes_u16 {
        return PipelinePosition.decode;
    }
    if domain == ImageDomain.linear_cfa_mosaic_f32 {
        return PipelinePosition.mosaic_normalization;
    }
    if domain == ImageDomain.camera_linear_rgb_f32 {
        return PipelinePosition.demosaic;
    }
    if domain == ImageDomain.scene_linear_rgb_f32 {
        return PipelinePosition.camera_characterization;
    }
    if domain == ImageDomain.view_referred_rgb_f32
    or domain == ImageDomain.linear_srgb_f32
    or domain == ImageDomain.encoded_srgb_f32 {
        return PipelinePosition.view_transform;
    }
    return PipelinePosition.output_transform;
}

pub fn position_for_domain_code(domain: u32): u32 {
    if not valid_domain_code(domain) {
        return 0;
    }
    return position_for_domain(domain as ImageDomain) as u32;
}

// Domains admitted on the output side of a position. This is intentionally
// about the data contract, not the operation family.
pub fn domain_admitted_at(position: PipelinePosition, domain: ImageDomain): bool {
    if position == PipelinePosition.decode {
        return domain == ImageDomain.sensor_codes_u16;
    }
    if position == PipelinePosition.mosaic_normalization {
        return domain == ImageDomain.linear_cfa_mosaic_f32;
    }
    if position == PipelinePosition.demosaic {
        return domain == ImageDomain.camera_linear_rgb_f32;
    }
    if position == PipelinePosition.camera_characterization
    or position == PipelinePosition.scene_develop {
        return domain == ImageDomain.scene_linear_rgb_f32;
    }
    if position == PipelinePosition.view_transform {
        return domain == ImageDomain.view_referred_rgb_f32
        or domain == ImageDomain.linear_srgb_f32
        or domain == ImageDomain.encoded_srgb_f32;
    }
    if position == PipelinePosition.output_transform {
        return domain == ImageDomain.output_ready
        or domain == ImageDomain.output_rgb8
        or domain == ImageDomain.output_rgb16;
    }
    return false;
}
