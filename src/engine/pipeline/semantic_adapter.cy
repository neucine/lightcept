import .engine.core.image_pipeline;

// Data-only semantic adapter contract. An adapter describes a named fragment
// of core operations; it does not execute pixels or own a backend.
pub const contract_version: u32 = 1;

pub struct OperationPort {
    pub name: string;
    pub domain: image_pipeline.ImageDomain;
}

pub struct OperationStep {
    pub operation: string;
    pub algorithm_version: u32;
    pub input_domain: image_pipeline.ImageDomain;
    pub output_domain: image_pipeline.ImageDomain;
}

pub struct AnalysisTap {
    pub operation: string;
    pub domain: image_pipeline.ImageDomain;
}

pub struct SemanticOperationRequest {
    pub semantic_id: string;
    pub adapter_version: u32;
    pub position: image_pipeline.PipelinePosition;
    pub input: OperationPort;
    pub output: OperationPort;
}

pub struct OperationFragment {
    pub semantic_id: string;
    pub adapter_version: u32;
    pub position: image_pipeline.PipelinePosition;
    pub input: OperationPort;
    pub output: OperationPort;
    pub steps: [:]OperationStep;
    pub analysis: [:]AnalysisTap;
    pub resource_limit: usize;
    pub cancellation_required: bool;
}

pub fn valid_request(request: &const SemanticOperationRequest): bool {
    return request.semantic_id.len() > 0
    and request.adapter_version == contract_version;
}

// A fragment must form one contiguous typed chain from its declared input port
// to its declared output port. Position checks catch a fragment that claims an
// earlier boundary than the domain it produces can occupy.
pub fn valid_fragment(fragment: &const OperationFragment): bool {
    if fragment.semantic_id.len() == 0
    or fragment.adapter_version != contract_version
    or fragment.steps.len() == 0 {
        return false;
    }
    const input_position = image_pipeline.position_for_domain(
        fragment.input.domain
    ) as u32;
    const output_position = image_pipeline.position_for_domain(
        fragment.output.domain
    ) as u32;
    if input_position > fragment.position as u32
    or output_position > fragment.position as u32 {
        return false;
    }

    var index: usize = 0;
    var domain = fragment.input.domain;
    while index < fragment.steps.len() {
        if fragment.steps[index].operation.len() == 0
        or fragment.steps[index].algorithm_version == 0
        or fragment.steps[index].input_domain != domain {
            return false;
        }
        domain = fragment.steps[index].output_domain;
        index = index + 1;
    }
    return domain == fragment.output.domain;
}
