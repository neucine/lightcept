import .engine.core.image_pipeline;
import { ImageDomain, PipelinePosition } from .engine.core.image_pipeline;
import .engine.pipeline.semantic_adapter;

fn scene_port(): semantic_adapter.OperationPort {
    return {
        name: "image",
        domain: ImageDomain.scene_linear_rgb_f32
    };
}

test "a semantic request reuses the core position and domain vocabulary" {
    const request: semantic_adapter.SemanticOperationRequest = {
        semantic_id: "exposure",
        adapter_version: semantic_adapter.contract_version,
        position: PipelinePosition.scene_develop,
        input: scene_port(),
        output: scene_port()
    };
    assert(semantic_adapter.valid_request(&request));
    var invalid = request;
    invalid.adapter_version = 2;
    assert(not semantic_adapter.valid_request(&invalid));
}

test "a semantic fragment is one contiguous typed operation chain" {
    const steps: [:]semantic_adapter.OperationStep = [{
        operation: "working_to_linear_srgb",
        algorithm_version: 1,
        input_domain: ImageDomain.scene_linear_rgb_f32,
        output_domain: ImageDomain.linear_srgb_f32
    }, {
        operation: "srgb_transfer",
        algorithm_version: 1,
        input_domain: ImageDomain.linear_srgb_f32,
        output_domain: ImageDomain.encoded_srgb_f32
    }];
    const analysis: [:]semantic_adapter.AnalysisTap = [];
    const fragment: semantic_adapter.OperationFragment = {
        semantic_id: "view",
        adapter_version: semantic_adapter.contract_version,
        position: PipelinePosition.view_transform,
        input: scene_port(),
        output: {
            name: "view",
            domain: ImageDomain.encoded_srgb_f32
        },
        steps: steps,
        analysis: analysis,
        resource_limit: 16777216,
        cancellation_required: true
    };
    assert(semantic_adapter.valid_fragment(&fragment));
}

test "a fragment rejects a broken domain chain or an earlier position" {
    const steps: [:]semantic_adapter.OperationStep = [{
        operation: "working_to_linear_srgb",
        algorithm_version: 1,
        input_domain: ImageDomain.scene_linear_rgb_f32,
        output_domain: ImageDomain.linear_srgb_f32
    }];
    const fragment: semantic_adapter.OperationFragment = {
        semantic_id: "view",
        adapter_version: semantic_adapter.contract_version,
        position: PipelinePosition.view_transform,
        input: scene_port(),
        output: {
            name: "view",
            domain: ImageDomain.encoded_srgb_f32
        },
        steps: steps,
        analysis: [],
        resource_limit: 16777216,
        cancellation_required: true
    };
    assert(not semantic_adapter.valid_fragment(&fragment));

    const valid_steps: [:]semantic_adapter.OperationStep = [{
        operation: "working_to_linear_srgb",
        algorithm_version: 1,
        input_domain: ImageDomain.scene_linear_rgb_f32,
        output_domain: ImageDomain.linear_srgb_f32
    }, {
        operation: "srgb_transfer",
        algorithm_version: 1,
        input_domain: ImageDomain.linear_srgb_f32,
        output_domain: ImageDomain.encoded_srgb_f32
    }];
    var early = fragment;
    early.steps = valid_steps;
    early.position = PipelinePosition.scene_develop;
    assert(not semantic_adapter.valid_fragment(&early));
}
