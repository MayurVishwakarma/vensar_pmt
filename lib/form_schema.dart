enum OmsFieldType { text, number, boolean, image, choice, location }

class ChecklistField {
  const ChecklistField({
    required this.id,
    required this.label,
    required this.type,
    this.options = const [],
    this.allowDecimal = false,
  });

  final String id;
  final String label;
  final OmsFieldType type;
  final List<String> options;
  final bool allowDecimal;
}

class ChecklistSection {
  const ChecklistSection({
    required this.process,
    required this.subProcess,
    required this.fields,
  });

  final String process;
  final String subProcess;
  final List<ChecklistField> fields;
}

const Map<String, String> kHeaderLabels = {
  'name': 'Name',
  'chak_no': 'Chak No.',
  'area': 'Area',
  'village_name': 'Village Name',
};

const List<ChecklistSection> kSections = [
  ChecklistSection(
    process: 'Pipe Laying',
    subProcess: 'Inlet Pipe Laying',
    fields: [
      ChecklistField(
        id: 'inlet_pipe_jointed',
        label: 'Check 110mm OMS inlet Pipe Jointed with Pipeline',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'inlet_pipe_size',
        label: 'Inlet Pipe Size',
        type: OmsFieldType.number,
        allowDecimal: true,
      ),
      ChecklistField(
        id: 'inlet_pipe_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'inlet_pipe_line_image',
        label: 'Inlet pipe line laying and jointing',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Pipe Laying',
    subProcess: 'Outlet Pipe Laying',
    fields: [
      ChecklistField(
        id: 'outlet_pipe_count',
        label: 'Number of Outlet Pipes',
        type: OmsFieldType.number,
      ),
      ChecklistField(
        id: 'outlet_pipe_jointed',
        label: 'Check 63mm OMS outlet Pipes Jointed with Pipelines',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'outlet_pipe_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'outlet_pipe_line_image',
        label: 'Outlet pipe line laying and jointing',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Pipe Laying',
    subProcess: 'OMS Location Finalisation',
    fields: [
      ChecklistField(
        id: 'node_location',
        label: 'Update Node Location From Google Maps',
        type: OmsFieldType.location,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Installation Status',
    subProcess: 'Padestal and Enclosure Installation',
    fields: [
      ChecklistField(
        id: 'pedestal_contractor_name',
        label: 'Activity Done By Contractor (Name)',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'pedestal_excavation_depth',
        label: 'Check Excavation for OMS up to 0.9 Meter Depth',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_rcc_block',
        label:
            'Check Placement of Reinforced Cement Concrete (RCC) precast block',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_level',
        label:
            'Check the placement and horizontality of the pedestal inside the chamber using a spirit level',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_ms_companion_flange',
        label:
            'Check MS Companion Flange (100mm) provided at the inlet pipe Stub End',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_butt_fusion',
        label: 'Check All the Butt Fusion Joints are Properly welded',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_encloser_cabinet',
        label: 'Check Installation of Encloser cabinet',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_sub_chaks',
        label: 'Check Number of Sub-Chaks',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_outlet_identification',
        label: 'Check Outlet Pipe Identification and Marking',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_backfilling',
        label:
            'Check Backfilling of excavation after installation completion, with proper compaction up to original level',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'pedestal_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'pedestal_spirit_x',
        label: 'Spirit level x-axis',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'pedestal_spirit_y',
        label: 'Spirit level y-axis',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'pedestal_open_door_image',
        label:
            'Full photo of Oms installation before backfilling with open door',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'pedestal_close_door_image',
        label:
            'Full photo of Oms installation after backfilling with close door',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Installation Status',
    subProcess: 'Mechanical Accessories Installation',
    fields: [
      ChecklistField(
        id: 'mechanical_contractor_name',
        label: 'Activity Done By Contractor (Name)',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_inlet_manifold',
        label: 'Check Installation of Inlet Manifold assembly',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_air_release_valve',
        label:
            'Check Installation of air release valve with isolation ball valve.',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_butterfly_valve',
        label:
            'Check Installation of a butterfly valve with gasket and nut bolt.',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_strainer',
        label: 'Check Installation of Strainer with Gasket and Nut bolt',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_pfcmd',
        label: 'Check Installation of PFCMD with Gasket and Nut Bolt.',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_outlet_manifold',
        label: 'Check Installation of Outlet Manifold assembly',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_nut_bolts',
        label: 'Check all Nut Bolts are properly Tighten',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_victaulic_joints',
        label: 'Check all Victaulic Joints are properly fixed & tighten',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_on_off_valve',
        label: 'Check Installation of ON-OFF valve',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_mta_fitting',
        label: 'Check Installation & Tightness of MTA Compression Fitting',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'mechanical_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_open_door',
        label: 'Open door',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'mechanical_close_door',
        label: 'Close door',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Installation Status',
    subProcess: 'Automation Installation',
    fields: [
      ChecklistField(
        id: 'automation_contractor_name',
        label: 'Activity Done By Contractor (Name)',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'automation_rtu_controller',
        label: 'Check Installation of RTU Controller with Clamp & Nut Bolt',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_antenna',
        label: 'Check Installation of Antenna MS Pipe & Antenna with Nut Bolt',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_door_switch',
        label: 'Check Installation of door Switch with Nut Bolt',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_hydraulic_tubing',
        label: 'Check Installation of Hydraulic Tubing',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_pu_fittings',
        label: 'Check Installation of All PU Fittings & Elbows',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_pressure_transducer',
        label:
            'Check Installation and Connection of Pressure Transducer with RTU Controller',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_water_meter_connection',
        label: 'Check Connection of Water Meter with RTU Controller',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_cable_dressing',
        label: 'Check Cable & Hydraulic Tubing Dressing',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_cable_gland',
        label: 'Check RTU Controller Cable Gland Fitting',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'automation_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'automation_rtu_controller_image',
        label: 'RTU Controller',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'automation_door_switch_image',
        label: 'Door Switch',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'automation_full_close_door',
        label: 'Full Photo of Oms (with close door)',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Flushing Status',
    subProcess: 'Flushing Data Record',
    fields: [
      ChecklistField(
        id: 'flushing_duration',
        label: 'Total Duration (Minutes)',
        type: OmsFieldType.number,
      ),
      ChecklistField(
        id: 'flushed',
        label: 'Flushed',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'water_clarity_status',
        label: 'Water Clarity Status',
        type: OmsFieldType.choice,
        options: ['Clear', 'Moderate', 'Turbid'],
      ),
      ChecklistField(
        id: 'leakage_observed',
        label: 'Any Leakage Observed in OMS Inlet (Yes/No)',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'flushing_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'flushing_photo',
        label: 'Photo of flushing',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'flushing_leakage_photo',
        label: 'Photo of leakage',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Commissioning Status',
    subProcess: 'Dry Commissioning',
    fields: [
      ChecklistField(
        id: 'dry_online_status',
        label: 'Check Online Status In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_pfcmd_solenoid',
        label: 'Check PFCMD Solenoid Operation Through The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_on_off_solenoid',
        label: 'Check ON-OFF Valve Solenoid Operation Through The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_commanded_valve',
        label:
            'Check whether the specific valve that was commanded has opened or not',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_pressure_zero',
        label: 'Check Pressure Transmitter Reading is Zero',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_door_switch_status',
        label: 'Check Door Switch Status In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_water_meter',
        label: 'Check Water Meter Connection & Reading',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_battery_health',
        label: 'Check Battery Healthiness Status In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_controller_lora',
        label: 'Check Controller Lora Id In Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'dry_signal_strength',
        label: 'Check Signal Strength',
        type: OmsFieldType.choice,
        options: ['Poor', 'Good', 'Excellent'],
      ),
      ChecklistField(
        id: 'dry_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'dry_scada_detail_image',
        label: 'Oms detail view screen from scada',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'dry_scada_realtime_image',
        label: 'Realtime valve operation on scada',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Commissioning Status',
    subProcess: 'Wet Commissioning',
    fields: [
      ChecklistField(
        id: 'wet_pfcmd_valve',
        label: 'Check PFCMD Valve Operation Through The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_on_valve',
        label: 'Check ON-VALVE Operation Through The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_commanded_valve',
        label:
            'Check whether the specific valve that was commanded has opened or not',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_node_schedule',
        label: 'Check Node-Schedule Operation Through The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_water_meter',
        label: 'Check Water Meter Readings & Flow In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_inlet_pressure',
        label: 'Check Inlet Pressure Reading In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_door_switch_status',
        label: 'Check Door Switch Status In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_battery_health',
        label: 'Check Battery Healthiness Status In The Web-SCADA',
        type: OmsFieldType.boolean,
      ),
      ChecklistField(
        id: 'wet_signal_strength',
        label: 'Check Signal Strength',
        type: OmsFieldType.choice,
        options: ['Poor', 'Good', 'Excellent'],
      ),
      ChecklistField(
        id: 'wet_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'wet_scada_detail_image',
        label: 'Oms detail view screen from scada',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'wet_scada_realtime_image',
        label: 'Realtime valve operation on scada',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Rectification Status',
    subProcess: 'Mechanical Rectification',
    fields: [
      ChecklistField(
        id: 'mechanical_rectification_leakage',
        label: 'Visit For OMS Leakage Rectification Purpose',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_rectification_reinstall',
        label: 'Visit For OMS Material Reinstallation Purpose',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_rectification_other',
        label: 'Other',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_rectification_remark',
        label: 'Remark',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'mechanical_rectification_image',
        label: 'Image',
        type: OmsFieldType.image,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Rectification Status',
    subProcess: 'Automation Work Rectification',
    fields: [
      ChecklistField(
        id: 'automation_rectification_offline',
        label: 'Visit For Offline OMS Rectification Purpose',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'automation_rectification_reinstall',
        label: 'Visit For OMS Material Reinstallation Purpose',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'automation_rectification_other',
        label: 'Other',
        type: OmsFieldType.text,
      ),
    ],
  ),
  ChecklistSection(
    process: 'Rectification Status',
    subProcess: 'Theft, Damage & Reinstallation',
    fields: [
      ChecklistField(
        id: 'theft_damage_material',
        label: 'Select The Material Theft & Damage On The Node',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'theft_damage_image_1',
        label: 'Image 1',
        type: OmsFieldType.image,
      ),
      ChecklistField(
        id: 'reinstalled_material',
        label: 'Select The Material You Reinstalled On The Node',
        type: OmsFieldType.text,
      ),
      ChecklistField(
        id: 'theft_damage_image_2',
        label: 'Image 2',
        type: OmsFieldType.image,
      ),
    ],
  ),
];
