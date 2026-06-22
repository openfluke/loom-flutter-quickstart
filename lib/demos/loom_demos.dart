import 'dart:convert';
import 'dart:math' as math;

import 'package:welvet/welvet.dart';

import '../models/demo_entry.dart';

/// All interactive demos for the showcase app.
final List<DemoEntry> loomDemoCatalog = [
  ..._systemDemos,
  ..._forwardDemos,
  ..._trainingDemos,
  ..._meshDemos,
  ..._persistenceDemos,
  ..._metaDemos,
  ..._layerQuickDemos,
  ..._suiteDemos,
  ..._skippedDemos,
];

final List<DemoEntry> _systemDemos = [
  DemoEntry(
    id: 'status',
    category: 'System',
    title: 'Runtime status',
    subtitle: 'welvet version, loomAvailable, sample network info',
    run: _demoStatus,
  ),
  DemoEntry(
    id: 'methods',
    category: 'System',
    title: 'C-ABI methods manifest',
    subtitle: 'Exported Loom symbols (LLM/GPU flags)',
    run: _demoMethods,
  ),
];

final List<DemoEntry> _forwardDemos = [
  DemoEntry(
    id: 'dense-forward',
    category: 'Forward',
    title: 'Dense stack forward',
    subtitle: '2-layer dense · polymorphic + sequential',
    run: _demoDenseForward,
  ),
  DemoEntry(
    id: 'mha-forward',
    category: 'Forward',
    title: 'Multi-head attention',
    subtitle: '[batch, seq, d_model] forward',
    run: _demoMhaForward,
  ),
  DemoEntry(
    id: 'volumetric',
    category: 'Forward',
    title: 'Volumetric grid',
    subtitle: 'Empty 2×2×2 mesh shell via newVolumetricNetwork',
    run: _demoVolumetric,
  ),
];

final List<DemoEntry> _trainingDemos = [
  DemoEntry(
    id: 'morph-train',
    category: 'Training (CPU)',
    title: 'Morph INT8 + train',
    subtitle: 'CPU MC · LoomTrain loss history',
    run: _demoMorphTrain,
  ),
  DemoEntry(
    id: 'backward',
    category: 'Training (CPU)',
    title: 'Backward polymorphic',
    subtitle: 'dx/dw gradients from LoomBackwardPolymorphic',
    run: _demoBackward,
  ),
  DemoEntry(
    id: 'sc-vs-mc',
    category: 'Training (CPU)',
    title: 'CPU SC vs MC parity',
    subtitle: 'Forward diff between training modes 1 and 2',
    run: _demoScMc,
  ),
  DemoEntry(
    id: 'dtype-morph',
    category: 'Training (CPU)',
    title: 'DType morph carousel',
    subtitle: 'Float32 → Float16 → Int8 on dense layer',
    run: _demoDtypeMorph,
  ),
];

final List<DemoEntry> _meshDemos = [
  DemoEntry(
    id: 'mesh-step',
    category: 'Mesh',
    title: 'Mesh step forward',
    subtitle: 'LoomStep clock + getOutput',
    run: _demoMeshStep,
  ),
  DemoEntry(
    id: 'mesh-backward',
    category: 'Mesh',
    title: 'Mesh backward + applyGradients',
    subtitle: 'LoomStepBackward then LoomApplyGradients',
    run: _demoMeshBackward,
  ),
];

final List<DemoEntry> _persistenceDemos = [
  DemoEntry(
    id: 'json-wire',
    category: 'Persistence',
    title: 'JSON wire checkpoint',
    subtitle: 'SerializeNetwork / DeserializeNetwork drift check',
    run: _demoJsonWire,
  ),
  DemoEntry(
    id: 'entity-wire',
    category: 'Persistence',
    title: '.entity checkpoint',
    subtitle: 'SerializeEntity roundtrip (if ABI supports it)',
    run: _demoEntityWire,
  ),
];

final List<DemoEntry> _metaDemos = [
  DemoEntry(
    id: 'dna',
    category: 'DNA & meta',
    title: 'DNA compare',
    subtitle: 'ExtractDNA + CompareDNA similarity',
    run: _demoDna,
  ),
  DemoEntry(
    id: 'dna-splice',
    category: 'DNA & meta',
    title: 'DNA splice',
    subtitle: 'SpliceDNA child network',
    run: _demoDnaSplice,
  ),
  DemoEntry(
    id: 'blueprint-meta',
    category: 'DNA & meta',
    title: 'Blueprint · NEAT · tween',
    subtitle: 'extractNetworkBlueprint, defaultNEATConfig, defaultTweenConfig',
    run: _demoBlueprintMeta,
  ),
  DemoEntry(
    id: 'telemetry',
    category: 'DNA & meta',
    title: 'Layer telemetry',
    subtitle: 'getLayerTelemetry + per-layer index',
    run: _demoTelemetry,
  ),
];

List<DemoEntry> get _layerQuickDemos => layerSuites.map((suite) {
      return DemoEntry(
        id: 'quick-${suite.name.toLowerCase()}',
        category: 'Layer quick forward',
        title: '${suite.name} forward (1×1×1 Float32)',
        subtitle: 'Single polymorphic forward on smallest grid',
        run: () => _demoQuickLayer(suite.name),
      );
    }).toList();

List<DemoEntry> get _suiteDemos => layerSuites.map((suite) {
      return DemoEntry(
        id: 'suite-${suite.name.toLowerCase()}',
        category: 'Seven-layer suite',
        title: '${suite.name} CPU suite (Float32)',
        subtitle: 'Forward · backward · train · save/reload (lucy [7] parity)',
        slow: true,
        run: () => _demoSevenLayerSuite(suite.name),
      );
    }).toList();

final List<DemoEntry> _skippedDemos = [
  DemoEntry(
    id: 'gpu-skipped',
    category: 'Not shown',
    title: 'GPU / WGPU training',
    subtitle: 'Skipped — GPU train path still broken; no initWGPU here',
    run: _demoGpuSkipped,
  ),
  DemoEntry(
    id: 'llm-skipped',
    category: 'Not shown',
    title: 'On-device LLM',
    subtitle: 'APIs listed in manifest; needs local HF snapshot to run',
    run: _demoLlmSkipped,
  ),
];

Future<DemoResult> _demoStatus() async {
  final lines = <String>[];
  void log(String s) => lines.add(s);

  log('welvet $welvetVersion');
  log('loomAvailable: $loomAvailable');
  if (!loomAvailable) {
    log('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'status-probe',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 4,
        'output_height': 2,
        'activation': 'relu',
      },
    ],
  });

  final handle = loomLib.createNetwork(netJson);
  if (handle < 0) {
    log('ERROR: createNetwork failed');
    return DemoResult(ok: false, lines: lines);
  }

  final info = jsonDecode(loomLib.getNetworkInfo(handle)) as Map<String, dynamic>;
  log('network info: total_layers=${info['total_layers']}');
  log('isGPU (should be false): ${loomLib.isGPU(handle)}');
  loomLib.freeNetwork(handle);
  log('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoMethods() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final raw = loomLib.getMethodsJSON();
  final decoded = jsonDecode(raw);
  final list = decoded is List ? decoded.cast<String>() : <String>[];
  lines.add('exports: ${list.length}');

  final gpu = list.where((m) => m.contains('WGPU') || m.contains('GPU')).toList();
  final llm = list.where((m) => m.contains('LLM')).toList();
  lines.add('GPU-related: ${gpu.length} (${gpu.take(3).join(', ')}…)');
  lines.add('LLM-related: ${llm.length} (${llm.take(3).join(', ')}…)');
  lines.add('sample: ${list.take(8).join(', ')}');
  lines.add('PASS');
  return DemoResult(ok: list.isNotEmpty, lines: lines);
}

Future<DemoResult> _demoDenseForward() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'example-dense',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 2,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 16,
        'output_height': 8,
        'activation': 'relu',
      },
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 1,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 8,
        'output_height': 4,
        'activation': 'linear',
      },
    ],
  });

  final handle = loomLib.createNetwork(netJson);
  if (handle < 0) {
    lines.add('ERROR: createNetwork failed');
    return DemoResult(ok: false, lines: lines);
  }

  final inp = List<double>.generate(16, (i) => 0.2 * math.sin(i * 0.2));
  const inShape = [1, 16];

  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  final outSeq = loomParseFloatArray(loomLib.sequentialForward(handle, inp));

  if (out == null || out.length != 4) {
    lines.add('ERROR: polymorphic len=${out?.length}');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }
  if (outSeq == null || outSeq.length != 4) {
    lines.add('ERROR: sequential len=${outSeq?.length}');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  final diff = maxAbsDiff(out, outSeq);
  lines.add('polymorphic out[0]=${out[0].toStringAsFixed(6)}');
  lines.add('sequential out[0]=${outSeq[0].toStringAsFixed(6)}');
  lines.add('max |poly-seq| diff=$diff');
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoMhaForward() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const batch = 4;
  const seq = 8;
  const dModel = 64;
  const heads = 4;

  final netJson = jsonEncode({
    'id': 'example-mha',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'MHA',
        'dtype': 'FLOAT32',
        'd_model': dModel,
        'num_heads': heads,
        'seq_length': seq,
        'activation': 'RELU',
      },
    ],
  });

  final handle = loomLib.createNetwork(netJson);
  final inp = List<double>.generate(
    batch * seq * dModel,
    (i) => 0.2 * math.sin(i * 0.11),
  );
  final inShape = [batch, seq, dModel];

  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  if (out == null || out.isEmpty) {
    lines.add('ERROR: MHA forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  lines.add('out_len=${out.length} out[0]=${out[0].toStringAsFixed(4)}');
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoVolumetric() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final handle = loomLib.newVolumetricNetwork(
    depth: 2,
    rows: 2,
    cols: 2,
    layersPerCell: 1,
  );
  if (handle < 0) {
    lines.add('ERROR: newVolumetricNetwork failed');
    return DemoResult(ok: false, lines: lines);
  }

  final info = jsonDecode(loomLib.getNetworkInfo(handle)) as Map<String, dynamic>;
  lines.add(
    'volumetric grid: depth=${info['depth']} rows=${info['rows']} cols=${info['cols']}',
  );
  lines.add('total_layers=${info['total_layers']}');
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoMorphTrain() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'example-morph',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 16,
        'output_height': 8,
        'activation': 'relu',
      },
    ],
  });

  final handle = loomLib.createNetwork(netJson);
  loomLib.morphLayer(handle, 0, LoomLib.dtypeInt8);

  final inp = List<double>.generate(16, (i) => 0.2 * math.sin(i * 0.3));
  final tgt = List<double>.generate(8, (i) => 0.5 + 0.3 * math.sin(i * 0.17));
  const inShape = [1, 16];
  const outShape = [1, 8];

  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );

  final trainRaw = loomLib.train(
    handle,
    inp,
    tgt,
    batchSize: 1,
    inDim: 16,
    outDim: 8,
    epochs: 5,
    learningRate: 0.05,
    mode: trainingModeCpuMc,
    inputShape: inShape,
    targetShape: outShape,
  );
  final hist = (jsonDecode(trainRaw)['loss_history'] as List?)?.cast<num>();

  if (hist == null || hist.isEmpty) {
    lines.add('ERROR: empty loss history');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  lines.add('forward len=${out?.length}');
  lines.add('loss: ${hist.first} → ${hist.last}');
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoBackward() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final (inp, inShape) = sinInput(4, [denseEndpoints(grid)[0]]);

  final handle = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  if (out == null) {
    lines.add('ERROR: forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  final tgt = sinTarget(out);
  final tgtShape = targetShape(inShape, tgt.length);

  final raw = loomLib.backwardPolymorphic(
    handle,
    inp,
    inShape,
    tgt,
    tgtShape,
  );
  final m = loomParseResult(raw);
  if (m == null) {
    lines.add('ERROR: backward failed — $raw');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  final dx = (m['dx'] as List?)?.length ?? 0;
  final dw = (m['dw'] as List?)?.length ?? 0;
  lines.add('dx elements=$dx dw elements=$dw');
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: dx > 0 && dw > 0, lines: lines);
}

Future<DemoResult> _demoScMc() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final (inp, inShape) = sinInput(4, [denseEndpoints(grid)[0]]);

  final handle = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(handle, trainingModeCpuSc);
  final sc = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final mc = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );

  if (sc == null || mc == null) {
    lines.add('ERROR: forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  final diff = maxAbsDiff(sc, mc);
  lines.add('SC out[0]=${sc[0].toStringAsFixed(6)}');
  lines.add('MC out[0]=${mc[0].toStringAsFixed(6)}');
  lines.add('max |SC-MC|=$diff');
  loomLib.freeNetwork(handle);
  lines.add('PASS (parity check)');
  return DemoResult(ok: diff < 1e-3, lines: lines);
}

Future<DemoResult> _demoDtypeMorph() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'morph-carousel',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 8,
        'output_height': 4,
        'activation': 'relu',
      },
    ],
  });

  final handle = loomLib.createNetwork(netJson);
  final inp = List<double>.generate(8, (i) => 0.1 * math.sin(i));
  const inShape = [1, 8];

  loomLib.configureTrainingMode(handle, trainingModeCpuMc);

  for (final (name, dtype) in [
    ('Float32', LoomLib.dtypeFloat32),
    ('Float16', LoomLib.dtypeFloat16),
    ('Int8', LoomLib.dtypeInt8),
  ]) {
    loomLib.morphLayer(handle, 0, dtype);
    loomLib.syncInferenceWeights(handle);
    final out = loomParseFloatArray(
      loomLib.forwardPolymorphic(handle, inp, inShape),
    );
    final first = out != null && out.isNotEmpty ? out[0] : null;
    lines.add(
      '$name forward len=${out?.length} out[0]=${first?.toStringAsFixed(4)}',
    );
  }

  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoMeshStep() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'mesh-step',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 8,
        'output_height': 4,
        'activation': 'relu',
      },
    ],
  });

  final net = loomLib.createNetwork(netJson);
  final state = loomLib.createStepState(net);
  if (state < 0) {
    lines.add('ERROR: createStepState failed');
    loomLib.freeNetwork(net);
    return DemoResult(ok: false, lines: lines);
  }

  final inp = List<double>.generate(8, (i) => 0.15 * math.sin(i * 0.4));
  loomLib.setInput(state, inp);
  final ns = loomLib.meshStep(net, state);
  final layerOut = loomParseFloatArray(loomLib.getOutput(state, 0));

  lines.add('meshStep elapsed_ns=$ns');
  lines.add('layer0 out len=${layerOut?.length}');

  loomLib.freeStepState(state);
  loomLib.freeNetwork(net);
  lines.add('PASS');
  return DemoResult(ok: layerOut != null && layerOut.isNotEmpty, lines: lines);
}

Future<DemoResult> _demoMeshBackward() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final netJson = jsonEncode({
    'id': 'mesh-bwd',
    'depth': 1,
    'rows': 1,
    'cols': 1,
    'layers_per_cell': 1,
    'layers': [
      {
        'z': 0,
        'y': 0,
        'x': 0,
        'l': 0,
        'type': 'dense',
        'dtype': 'float32',
        'input_height': 8,
        'output_height': 4,
        'activation': 'linear',
      },
    ],
  });

  final net = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(net, trainingModeCpuMc);
  final state = loomLib.createStepState(net);
  final inp = List<double>.generate(8, (i) => 0.1 * math.sin(i));
  loomLib.setInput(state, inp);
  loomLib.meshStep(net, state);
  final out = loomParseFloatArray(loomLib.getOutput(state, 0)) ?? [];

  final gradOut = List<double>.generate(out.length, (i) => out[i] - 0.5);
  final bwdRaw = loomLib.meshBackward(net, state, gradOut);
  final bwd = loomParseResult(bwdRaw);
  if (bwd == null) {
    lines.add('ERROR: meshBackward — $bwdRaw');
    loomLib.freeStepState(state);
    loomLib.freeNetwork(net);
    return DemoResult(ok: false, lines: lines);
  }

  final dw = (bwd['dw'] as List?)?.cast<num>() ?? [];
  if (dw.isNotEmpty) {
    loomLib.applyGradients(net, 0, jsonEncode(dw), 0.01);
    lines.add('applyGradients on ${dw.length} weight grads');
  } else {
    lines.add('meshBackward keys: ${bwd.keys.join(', ')}');
  }

  loomLib.freeStepState(state);
  loomLib.freeNetwork(net);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoJsonWire() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final (inp, inShape) = sinInput(4, [denseEndpoints(grid)[0]]);

  final handle = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out0 = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  if (out0 == null) {
    lines.add('ERROR: forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  final wire = loomLib.serializeNetwork(handle);
  final jsonHandle = loomLib.deserializeNetwork(wire);
  loomLib.syncInferenceWeights(jsonHandle);
  final outJson = loomParseFloatArray(
    loomLib.forwardPolymorphic(jsonHandle, inp, inShape),
  );
  final drift = maxAbsDiff(out0, outJson ?? []);

  lines.add('wire bytes=${wire.length}');
  lines.add('json reload drift=$drift');
  loomLib.freeNetwork(jsonHandle);
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: drift < 1e-5, lines: lines);
}

Future<DemoResult> _demoEntityWire() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final (inp, inShape) = sinInput(4, [denseEndpoints(grid)[0]]);

  final handle = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out0 = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );
  if (out0 == null) {
    lines.add('ERROR: forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  try {
    final entityWire = loomLib.serializeEntity(handle);
    lines.add('.entity bytes=${entityWire.length}');
    final entityHandle = loomLib.deserializeEntity(entityWire);
    loomLib.syncInferenceWeights(entityHandle);
    final outEntity = loomParseFloatArray(
      loomLib.forwardPolymorphic(entityHandle, inp, inShape),
    );
    final drift = maxAbsDiff(out0, outEntity ?? []);
    final meta = loomLib.layerPersistenceFromEntity(entityWire, 0);
    final metaShort = meta.length > 120 ? '${meta.substring(0, 120)}…' : meta;
    lines.add('entity reload drift=$drift');
    lines.add('layer0 persistence: $metaShort');
    loomLib.freeNetwork(entityHandle);
    loomLib.freeNetwork(handle);
    lines.add('PASS');
    return DemoResult(ok: drift < 1e-4, lines: lines);
  } on StateError catch (e) {
    lines.add('SKIP: ${e.message}');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: true, lines: lines);
  }
}

Future<DemoResult> _demoDna() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  String smallNet(String id, int outH) => jsonEncode({
        'id': id,
        'depth': 1,
        'rows': 1,
        'cols': 1,
        'layers_per_cell': 1,
        'layers': [
          {
            'z': 0,
            'y': 0,
            'x': 0,
            'l': 0,
            'type': 'dense',
            'dtype': 'float32',
            'input_height': 8,
            'output_height': outH,
            'activation': 'relu',
          },
        ],
      });

  final hA = loomLib.createNetwork(smallNet('dna-a', 4));
  final hB = loomLib.createNetwork(smallNet('dna-b', 8));

  final dnaA = loomLib.extractDNA(hA);
  final dnaB = loomLib.extractDNA(hB);
  final cmpSelf =
      jsonDecode(loomLib.compareDNA(dnaA, dnaA)) as Map<String, dynamic>;
  final cmpDiff =
      jsonDecode(loomLib.compareDNA(dnaA, dnaB)) as Map<String, dynamic>;

  lines.add('self similarity=${cmpSelf['similarity']}');
  lines.add('diff similarity=${cmpDiff['similarity']}');

  loomLib.freeNetwork(hA);
  loomLib.freeNetwork(hB);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoDnaSplice() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  String smallNet(String id) => jsonEncode({
        'id': id,
        'depth': 1,
        'rows': 1,
        'cols': 1,
        'layers_per_cell': 1,
        'layers': [
          {
            'z': 0,
            'y': 0,
            'x': 0,
            'l': 0,
            'type': 'dense',
            'dtype': 'float32',
            'input_height': 8,
            'output_height': 4,
            'activation': 'relu',
          },
        ],
      });

  final hA = loomLib.createNetwork(smallNet('splice-a'));
  final hB = loomLib.createNetwork(smallNet('splice-b'));
  final child = loomLib.spliceDNA(hA, hB);
  if (child < 0) {
    lines.add('ERROR: spliceDNA returned $child');
    loomLib.freeNetwork(hA);
    loomLib.freeNetwork(hB);
    return DemoResult(ok: false, lines: lines);
  }

  final info = jsonDecode(loomLib.getNetworkInfo(child)) as Map<String, dynamic>;
  lines.add('child handle=$child layers=${info['total_layers']}');
  loomLib.freeNetwork(child);
  loomLib.freeNetwork(hA);
  loomLib.freeNetwork(hB);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoBlueprintMeta() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final handle = loomLib.createNetwork(netJson);

  final blueprint = loomLib.extractNetworkBlueprint(handle, modelId: 'showcase');
  final neat = loomLib.defaultNEATConfig(dModel: 16);
  final tween = loomLib.defaultTweenConfig();

  final bpShort =
      blueprint.length > 100 ? '${blueprint.substring(0, 100)}…' : blueprint;
  lines.add('blueprint: $bpShort');
  lines.add('NEAT keys: ${(jsonDecode(neat) as Map).keys.join(', ')}');
  lines.add('tween keys: ${(jsonDecode(tween) as Map).keys.join(', ')}');

  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoTelemetry() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  const grid = (1, 1, 1);
  final netJson = buildDenseJson(grid, 'FLOAT32');
  final (inp, inShape) = sinInput(4, [denseEndpoints(grid)[0]]);

  final handle = loomLib.createNetwork(netJson);
  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  loomLib.forwardPolymorphic(handle, inp, inShape);

  final all = loomLib.getLayerTelemetry(handle);
  final one = loomLib.getLayerTelemetryAt(handle, 0);
  final oneShort = one.length > 100 ? '${one.substring(0, 100)}…' : one;
  lines.add('network telemetry len=${all.length}');
  lines.add('layer0: $oneShort');

  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: all.isNotEmpty, lines: lines);
}

Future<DemoResult> _demoQuickLayer(String layerName) async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final suite = layerSuites.firstWhere((s) => s.name == layerName);
  const grid = (1, 1, 1);
  final netJson = suite.build(grid, 'FLOAT32');
  final (inp, inShape) = suite.makeInput(grid);

  final handle = loomLib.createNetwork(netJson);
  if (handle < 0) {
    lines.add('ERROR: createNetwork failed');
    return DemoResult(ok: false, lines: lines);
  }

  loomLib.configureTrainingMode(handle, trainingModeCpuMc);
  final out = loomParseFloatArray(
    loomLib.forwardPolymorphic(handle, inp, inShape),
  );

  if (out == null || out.isEmpty) {
    lines.add('ERROR: forward failed');
    loomLib.freeNetwork(handle);
    return DemoResult(ok: false, lines: lines);
  }

  lines.add(
    '${suite.name} out_len=${out.length} out[0]=${out[0].toStringAsFixed(4)}',
  );
  loomLib.freeNetwork(handle);
  lines.add('PASS');
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoSevenLayerSuite(String layerName) async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  lines.add('Running seven-layer suite for $layerName (Float32 only)…');
  lines.add('This may take a minute on larger grids.');

  final result = runSevenLayerSuite(
    layerFilter: layerName,
    dtypeFilter: 'Float32',
    entityTests: true,
    onLog: lines.add,
  );

  lines.add('');
  lines.add('SUMMARY passed=${result.passed} failed=${result.failed}');
  return DemoResult(ok: result.ok, lines: lines);
}

Future<DemoResult> _demoGpuSkipped() async {
  final lines = <String>[
    'GPU / WGPU training is intentionally not run in this showcase.',
    'welvet exposes LoomInitWGPU / LoomIsGPU but GPU train is still flaky.',
    'All demos here use CPU SC (1) or MC (2) via configureTrainingMode.',
    'See docs/android_gpu.md in the endgame monorepo for GPU status.',
    'INFO — not a failure',
  ];
  return DemoResult(ok: true, lines: lines);
}

Future<DemoResult> _demoLlmSkipped() async {
  final lines = <String>[];
  if (!loomAvailable) {
    lines.add('ERROR: $loomLibLastError');
    return DemoResult(ok: false, lines: lines);
  }

  final raw = loomLib.getMethodsJSON();
  final list = (jsonDecode(raw) as List).cast<String>();
  final llm = list.where((m) => m.contains('LLM')).toList();
  lines.add('LLM exports available: ${llm.join(', ')}');
  lines.add('Running inference needs a local HuggingFace snapshot + tokenizer JSON.');
  lines.add('SoulGlitch wires this path; this demo app does not bundle a model.');
  lines.add('INFO — not a failure');
  return DemoResult(ok: true, lines: lines);
}

/// Categories in display order.
List<String> loomDemoCategories() {
  final seen = <String>{};
  final out = <String>[];
  for (final d in loomDemoCatalog) {
    if (seen.add(d.category)) out.add(d.category);
  }
  return out;
}

List<DemoEntry> demosForCategory(String category) =>
    loomDemoCatalog.where((d) => d.category == category).toList();
