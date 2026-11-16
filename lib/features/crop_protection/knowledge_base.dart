/// Curated crop threat knowledge base used by the offline diagnosis engine.
///
/// Management notes are general good-practice guidance (IPM principles). They
/// are decision support only: always confirm with the local agricultural
/// extension service before applying any chemical control.
library;

enum ThreatKind { disease, pest }

class CropThreat {
  const CropThreat({
    required this.id,
    required this.name,
    required this.kind,
    required this.crops,
    required this.symptoms,
    required this.management,
  });

  final String id;
  final String name;
  final ThreatKind kind;
  final Set<String> crops;
  final Set<String> symptoms;
  final List<String> management;
}

/// Observable symptom ids mapped to plain-language labels.
const Map<String, String> symptomLabels = {
  'leaf_spots': 'Dark or brown spots on leaves',
  'concentric_rings': 'Target-like rings inside spots',
  'yellow_halo': 'Yellow halo around lesions',
  'water_soaked': 'Water-soaked or greasy lesions',
  'stem_lesions': 'Dark lesions on stems',
  'fruit_rot': 'Soft rot on fruit',
  'white_powder': 'White powdery coating',
  'rust_pustules': 'Orange or brown pustules on leaves',
  'leaf_curl': 'Curling or distorted leaves',
  'mosaic': 'Light and dark green mosaic pattern',
  'stippling': 'Tiny pale speckles on leaves',
  'webbing': 'Fine webbing on leaves',
  'leaf_holes': 'Chewed leaves or ragged holes',
  'frass': 'Droppings (frass) in leaf whorl',
  'insects_visible': 'Insects visible under leaves',
  'sticky_residue': 'Sticky honeydew residue',
  'yellowing': 'General yellowing',
  'stunted': 'Stunted growth',
  'wilting': 'Wilting even when soil is moist',
};

const List<String> supportedCrops = [
  'Tomato',
  'Potato',
  'Maize',
  'Cassava',
  'Rice',
  'Wheat',
  'Bean',
  'Cucumber',
  'Squash',
  'Mango',
];

const List<CropThreat> threatKnowledge = [
  CropThreat(
    id: 'early_blight',
    name: 'Early blight (Alternaria)',
    kind: ThreatKind.disease,
    crops: {'Tomato', 'Potato'},
    symptoms: {'leaf_spots', 'concentric_rings', 'yellow_halo', 'stem_lesions'},
    management: [
      'Remove and destroy the lowest infected leaves early.',
      'Mulch the soil and water at the base to keep foliage dry.',
      'Rotate away from solanaceous crops for at least two seasons.',
      'Use resistant varieties where available.',
      'Apply a locally registered fungicide only as advised by extension.',
    ],
  ),
  CropThreat(
    id: 'late_blight',
    name: 'Late blight (Phytophthora infestans)',
    kind: ThreatKind.disease,
    crops: {'Tomato', 'Potato'},
    symptoms: {'water_soaked', 'leaf_spots', 'fruit_rot', 'stem_lesions'},
    management: [
      'Act urgently: it can destroy a field within days in wet weather.',
      'Remove and bag infected plants; do not compost them.',
      'Avoid overhead irrigation and improve airflow between plants.',
      'Plant certified, resistant varieties and clean seed tubers.',
      'Notify your extension officer about a suspected outbreak.',
    ],
  ),
  CropThreat(
    id: 'powdery_mildew',
    name: 'Powdery mildew',
    kind: ThreatKind.disease,
    crops: {'Wheat', 'Squash', 'Cucumber', 'Bean'},
    symptoms: {'white_powder', 'leaf_curl', 'yellowing'},
    management: [
      'Improve spacing and airflow; avoid excess nitrogen fertiliser.',
      'Choose resistant cultivars when they are available locally.',
      'Remove heavily infected leaves.',
      'Use a labelled fungicide or sulphur product per local advice.',
    ],
  ),
  CropThreat(
    id: 'wheat_rust',
    name: 'Wheat rust',
    kind: ThreatKind.disease,
    crops: {'Wheat'},
    symptoms: {'rust_pustules', 'leaf_spots', 'yellowing'},
    management: [
      'Plant rust-resistant varieties and sow on time.',
      'Scout fields weekly from tillering onward.',
      'Apply a registered fungicide if threshold levels are reached.',
    ],
  ),
  CropThreat(
    id: 'bacterial_leaf_blight',
    name: 'Bacterial leaf blight',
    kind: ThreatKind.disease,
    crops: {'Rice'},
    symptoms: {'water_soaked', 'leaf_spots', 'yellowing', 'wilting'},
    management: [
      'Use certified, disease-free seed and resistant varieties.',
      'Avoid excessive nitrogen; manage water levels in the field.',
      'Remove weeds and infected stubble between seasons.',
    ],
  ),
  CropThreat(
    id: 'cassava_mosaic',
    name: 'Cassava mosaic disease',
    kind: ThreatKind.disease,
    crops: {'Cassava'},
    symptoms: {'mosaic', 'leaf_curl', 'stunted', 'yellowing'},
    management: [
      'Plant cuttings from clean, certified planting material only.',
      'Uproot and destroy infected plants promptly.',
      'Use tolerant varieties and control whitefly vectors.',
    ],
  ),
  CropThreat(
    id: 'mango_anthracnose',
    name: 'Mango anthracnose',
    kind: ThreatKind.disease,
    crops: {'Mango'},
    symptoms: {'fruit_rot', 'leaf_spots'},
    management: [
      'Prune for airflow and remove mummified fruit and dead twigs.',
      'Harvest carefully to avoid wounds; handle fruit gently.',
      'Apply protective fungicides around flowering as advised locally.',
    ],
  ),
  CropThreat(
    id: 'fall_armyworm',
    name: 'Fall armyworm',
    kind: ThreatKind.pest,
    crops: {'Maize', 'Rice', 'Wheat'},
    symptoms: {'leaf_holes', 'frass'},
    management: [
      'Scout whorls early and hand-pick larvae where practical.',
      'Encourage natural enemies and use push-pull intercrops.',
      'Use biopesticides (e.g. Metarhizium-based) where registered.',
      'Spray a labelled insecticide only when action thresholds are exceeded.',
    ],
  ),
  CropThreat(
    id: 'aphids',
    name: 'Aphids',
    kind: ThreatKind.pest,
    crops: {'Tomato', 'Potato', 'Bean', 'Cucumber', 'Wheat', 'Maize'},
    symptoms: {'leaf_curl', 'sticky_residue', 'insects_visible', 'stunted'},
    management: [
      'Protect ladybird beetles and lacewings; avoid broad-spectrum sprays.',
      'Use reflective mulch or yellow sticky traps to monitor.',
      'Spray a soap or neem-based product on infested colonies.',
      'Remove weeds that host aphids nearby.',
    ],
  ),
  CropThreat(
    id: 'spider_mites',
    name: 'Spider mites',
    kind: ThreatKind.pest,
    crops: {'Tomato', 'Bean', 'Cucumber', 'Cassava'},
    symptoms: {'stippling', 'webbing', 'yellowing'},
    management: [
      'Hose down foliage (especially undersides) to dislodge mites.',
      'Conserve predatory mites and avoid dusty, hot conditions.',
      'Rotate miticides with different modes of action if needed.',
    ],
  ),
];
