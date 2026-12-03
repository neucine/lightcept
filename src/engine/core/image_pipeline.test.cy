import { ImageDomain, PipelinePosition, domain_admitted_at, position_for_domain, position_for_domain_code } from .engine.core.image_pipeline;

test "serialized image domain codes stay stable" {
    assert(ImageDomain.sensor_codes_u16 as u32 == 1);
    assert(ImageDomain.linear_cfa_mosaic_f32 as u32 == 2);
    assert(ImageDomain.camera_linear_rgb_f32 as u32 == 3);
    assert(ImageDomain.scene_linear_rgb_f32 as u32 == 4);
    assert(ImageDomain.view_referred_rgb_f32 as u32 == 5);
    assert(ImageDomain.output_ready as u32 == 6);
    assert(ImageDomain.linear_srgb_f32 as u32 == 7);
    assert(ImageDomain.encoded_srgb_f32 as u32 == 8);
    assert(ImageDomain.output_rgb8 as u32 == 9);
    assert(ImageDomain.output_rgb16 as u32 == 10);
}

test "positions name the boundary that introduces each domain" {
    assert(position_for_domain(ImageDomain.sensor_codes_u16)
        == PipelinePosition.decode
    );
    assert(position_for_domain(ImageDomain.linear_cfa_mosaic_f32)
        == PipelinePosition.mosaic_normalization
    );
    assert(position_for_domain(ImageDomain.camera_linear_rgb_f32)
        == PipelinePosition.demosaic
    );
    assert(position_for_domain(ImageDomain.scene_linear_rgb_f32)
        == PipelinePosition.camera_characterization
    );
    assert(position_for_domain(ImageDomain.linear_srgb_f32)
        == PipelinePosition.view_transform
    );
    assert(position_for_domain(ImageDomain.encoded_srgb_f32)
        == PipelinePosition.view_transform
    );
    assert(position_for_domain(ImageDomain.output_ready)
        == PipelinePosition.output_transform
    );
}

test "domain admission distinguishes sample contracts from boundaries" {
    assert(domain_admitted_at(PipelinePosition.mosaic_normalization,
        ImageDomain.linear_cfa_mosaic_f32
    ));
    assert(domain_admitted_at(PipelinePosition.scene_develop,
        ImageDomain.scene_linear_rgb_f32
    ));
    assert(domain_admitted_at(PipelinePosition.view_transform,
        ImageDomain.encoded_srgb_f32
    ));
    assert(domain_admitted_at(PipelinePosition.output_transform,
        ImageDomain.output_rgb16
    ));
    assert(not domain_admitted_at(PipelinePosition.mosaic_normalization,
        ImageDomain.scene_linear_rgb_f32
    ));
    assert(position_for_domain_code(0) == 0);
    assert(position_for_domain_code(11) == 0);
}
