import 'package:drift/drift.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/tables.dart';
import 'package:want2dance/core/models/dance_style.dart';

class StepSeedItem {
  const StepSeedItem({
    required this.name,
    required this.danceStyle,
    this.notesPlainText = '',
    this.notesJson = defaultStepNotesJson,
    this.iconKey,
  });

  final String name;
  final DanceStyle danceStyle;
  final String notesPlainText;
  final String notesJson;
  final String? iconKey;
}

const String _seedFlagKey = 'initial_steps_seeded_v1';

/// Curated ISTD International Standard & Latin figures merged into one flat
/// list per dance (no Bronze / Silver / Gold split).
const List<StepSeedItem> initialStepSeeds = [
  // Waltz (waltze - Walc angielski)
  StepSeedItem(
    name: 'Closed Changes (R to L & L to R)',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Natural Turn', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Reverse Turn', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Natural Spin Turn', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Whisk', danceStyle: DanceStyle.waltze),
  StepSeedItem(
    name: 'Chassé from Promenade Position (PP)',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Closed Impetus', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Hesitation Change', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Outside Change', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Reverse Corté', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Back Whisk', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Basic Weave', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Double Reverse Spin', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Reverse Pivot', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Back Lock', danceStyle: DanceStyle.waltze),
  StepSeedItem(
    name: 'Progressive Chassé to Right',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Weave from PP', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Closed Telemark', danceStyle: DanceStyle.waltze),
  StepSeedItem(
    name: 'Open Telemark and Cross Hesitation',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Open Telemark and Wing', danceStyle: DanceStyle.waltze),
  StepSeedItem(
    name: 'Open Impetus and Cross Hesitation',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Open Impetus and Wing', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Outside Spin', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Turning Lock', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Drag Hesitation', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Left Whisk', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Contra Check', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Closed Wing', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Turning Lock to Right', danceStyle: DanceStyle.waltze),
  StepSeedItem(
    name: 'Fallaway Reverse and Slip Pivot',
    danceStyle: DanceStyle.waltze,
  ),
  StepSeedItem(name: 'Hover Corté', danceStyle: DanceStyle.waltze),
  StepSeedItem(name: 'Fallaway Whisk', danceStyle: DanceStyle.waltze),

  // Tango (tango - Tango)
  StepSeedItem(name: 'Walk', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Progressive Side Step', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Progressive Link', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Closed Promenade', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Rock Turn', danceStyle: DanceStyle.tango),
  StepSeedItem(
    name: 'Open Reverse Turn (Lady Outside)',
    danceStyle: DanceStyle.tango,
  ),
  StepSeedItem(name: 'Back Corté', danceStyle: DanceStyle.tango),
  StepSeedItem(
    name: 'Open Reverse Turn (Lady in Line)',
    danceStyle: DanceStyle.tango,
  ),
  StepSeedItem(
    name: 'Progressive Side Step Reverse Turn',
    danceStyle: DanceStyle.tango,
  ),
  StepSeedItem(name: 'Open Promenade', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'LF and RF Rocks', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Natural Twist Turn', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Natural Promenade Turn', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Promenade Link', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Four Step', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Back Open Promenade', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Outside Swivels', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Fallaway Promenade', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Four Step Change', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Brush Tap', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Fallaway Four Step', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Oversway', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Basic Reverse Turn', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'The Chase', danceStyle: DanceStyle.tango),
  StepSeedItem(
    name: 'Fallaway Reverse and Slip Pivot',
    danceStyle: DanceStyle.tango,
  ),
  StepSeedItem(name: 'Five Step', danceStyle: DanceStyle.tango),
  StepSeedItem(name: 'Contra Check', danceStyle: DanceStyle.tango),

  // Viennese Waltz (waltzv - Walc wiedeński)
  StepSeedItem(name: 'Natural Turn', danceStyle: DanceStyle.waltzv),
  StepSeedItem(name: 'Reverse Turn', danceStyle: DanceStyle.waltzv),
  StepSeedItem(
    name: 'Closed Change Forward (Natural to Reverse)',
    danceStyle: DanceStyle.waltzv,
  ),
  StepSeedItem(
    name: 'Closed Change Forward (Reverse to Natural)',
    danceStyle: DanceStyle.waltzv,
  ),
  StepSeedItem(
    name: 'Closed Change Backward (Natural to Reverse)',
    danceStyle: DanceStyle.waltzv,
  ),
  StepSeedItem(
    name: 'Closed Change Backward (Reverse to Natural)',
    danceStyle: DanceStyle.waltzv,
  ),
  StepSeedItem(name: 'Reverse Fleckerl', danceStyle: DanceStyle.waltzv),
  StepSeedItem(name: 'Natural Fleckerl', danceStyle: DanceStyle.waltzv),
  StepSeedItem(name: 'Contra Check', danceStyle: DanceStyle.waltzv),

  // Slow Foxtrot (foxtrot - Foxtrot)
  StepSeedItem(name: 'Feather Step', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Three Step', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Natural Turn', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Reverse Turn (with Feather Finish)',
    danceStyle: DanceStyle.foxtrot,
  ),
  StepSeedItem(name: 'Closed Impetus', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Natural Weave', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Change of Direction', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Basic Weave', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Closed Telemark', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Open Telemark and Feather Ending',
    danceStyle: DanceStyle.foxtrot,
  ),
  StepSeedItem(name: 'Top Spin', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Hover Feather', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Hover Telemark', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Hover Cross', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Open Telemark, Natural Turn, Outside Swivel and Feather Ending',
    danceStyle: DanceStyle.foxtrot,
  ),
  StepSeedItem(name: 'Open Impetus', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Weave from PP', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Reverse Weave', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(name: 'Natural Twist Turn', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Curved Feather to Back Feather',
    danceStyle: DanceStyle.foxtrot,
  ),
  StepSeedItem(name: 'Natural Zig-Zag from PP', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Fallaway Reverse and Slip Pivot',
    danceStyle: DanceStyle.foxtrot,
  ),
  StepSeedItem(name: 'Natural Hover Telemark', danceStyle: DanceStyle.foxtrot),
  StepSeedItem(
    name: 'Bounce Fallaway with Weave Ending',
    danceStyle: DanceStyle.foxtrot,
  ),

  // Quickstep (quickstep - Quickstep)
  StepSeedItem(name: 'Quarter Turn to Right', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Natural Turn', danceStyle: DanceStyle.quickstep),
  StepSeedItem(
    name: 'Natural Turn with Hesitation',
    danceStyle: DanceStyle.quickstep,
  ),
  StepSeedItem(name: 'Natural Pivot Turn', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Progressive Chassé', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Natural Spin Turn', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Chassé Reverse Turn', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Forward Lock', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Closed Impetus', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Backward Lock', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Reverse Pivot', danceStyle: DanceStyle.quickstep),
  StepSeedItem(
    name: 'Progressive Chassé to Right',
    danceStyle: DanceStyle.quickstep,
  ),
  StepSeedItem(
    name: 'Tipple Chassé to Right',
    danceStyle: DanceStyle.quickstep,
  ),
  StepSeedItem(name: 'Running Finish', danceStyle: DanceStyle.quickstep),
  StepSeedItem(
    name: 'Natural Turn and Backward Lock',
    danceStyle: DanceStyle.quickstep,
  ),
  StepSeedItem(name: 'Double Reverse Spin', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Quick Open Reverse', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Fishtail', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Running Right Turn', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Four Quick Run', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'V6', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Closed Telemark', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Cross Swivel', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Six Quick Run', danceStyle: DanceStyle.quickstep),
  StepSeedItem(name: 'Rumba Cross', danceStyle: DanceStyle.quickstep),
  StepSeedItem(
    name: 'Tipsy to Right and Left',
    danceStyle: DanceStyle.quickstep,
  ),
  StepSeedItem(name: 'Hover Corté', danceStyle: DanceStyle.quickstep),

  // Cha-cha (chaCha - Cha-cha)
  StepSeedItem(
    name: 'Basic Movements (Closed, Open, In Place)',
    danceStyle: DanceStyle.chaCha,
  ),
  StepSeedItem(name: 'New York', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Spot Turns to L or R', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Shoulder to Shoulder', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Hand to Hand', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Three Cha Cha Chas', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Side Steps', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'There and Back', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Time Steps', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Fan', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Alemana', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Hockey Stick', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Natural Top', danceStyle: DanceStyle.chaCha),
  StepSeedItem(
    name: 'Natural Opening Out Movement',
    danceStyle: DanceStyle.chaCha,
  ),
  StepSeedItem(name: 'Closed Hip Twist', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Open Hip Twist', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Reverse Top', danceStyle: DanceStyle.chaCha),
  StepSeedItem(
    name: 'Opening Out from Reverse Top',
    danceStyle: DanceStyle.chaCha,
  ),
  StepSeedItem(name: 'Aida', danceStyle: DanceStyle.chaCha),
  StepSeedItem(
    name: 'Spiral Turns (Spiral, Curl, Rope Spinning)',
    danceStyle: DanceStyle.chaCha,
  ),
  StepSeedItem(name: 'Cross Basic', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Cuban Breaks', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Chase', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Advanced Hip Twist', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Hip Twist Spiral', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Turkish Towel', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Sweetheart', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Follow My Leader', danceStyle: DanceStyle.chaCha),
  StepSeedItem(name: 'Foot Changes', danceStyle: DanceStyle.chaCha),

  // Samba (samba - Samba)
  StepSeedItem(
    name: 'Basic Movements (Natural, Reverse, Side, Progressive)',
    danceStyle: DanceStyle.samba,
  ),
  StepSeedItem(name: 'Whisks', danceStyle: DanceStyle.samba),
  StepSeedItem(
    name: 'Samba Walks (Promenade, Side, Stationary)',
    danceStyle: DanceStyle.samba,
  ),
  StepSeedItem(name: 'Rhythm Bounce', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Volta Movements', danceStyle: DanceStyle.samba),
  StepSeedItem(
    name: 'Travelling Bota Fogos Forward',
    danceStyle: DanceStyle.samba,
  ),
  StepSeedItem(name: 'Criss Cross Bota Fogos', danceStyle: DanceStyle.samba),
  StepSeedItem(
    name: 'Travelling Bota Fogos Back',
    danceStyle: DanceStyle.samba,
  ),
  StepSeedItem(name: 'Bota Fogos to PP and CPP', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Criss Cross Voltas', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Solo Spot Volta', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Foot Changes', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Shadow Travelling Volta', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Reverse Turn', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Corta Jaca', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Closed Rocks', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Open Rocks', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Back Rocks', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Plait', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Rolling off the Arm', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Argentine Crosses', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Maypole', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Shadow Circular Volta', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Contra Botafogos', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Roundabout', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Natural Roll', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Reverse Roll', danceStyle: DanceStyle.samba),
  StepSeedItem(
    name: 'Promenade and Counter Promenade Runs',
    danceStyle: DanceStyle.samba,
  ),
  StepSeedItem(name: 'Three Step Turn', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Samba Locks', danceStyle: DanceStyle.samba),
  StepSeedItem(name: 'Cruzados Walks and Locks', danceStyle: DanceStyle.samba),

  // Rumba (rumba - Rumba)
  StepSeedItem(
    name: 'Basic Movements (Closed, Open, In Place, Alternative)',
    danceStyle: DanceStyle.rumba,
  ),
  StepSeedItem(name: 'Cucarachas', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'New York', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Spot Turns to L or R', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Shoulder to Shoulder', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Hand to Hand', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Progressive Walks', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Side Steps', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Cuban Rocks', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Fan', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Alemana', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Hockey Stick', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Natural Top', danceStyle: DanceStyle.rumba),
  StepSeedItem(
    name: 'Opening Out to Right and Left',
    danceStyle: DanceStyle.rumba,
  ),
  StepSeedItem(
    name: 'Natural Opening Out Movement',
    danceStyle: DanceStyle.rumba,
  ),
  StepSeedItem(name: 'Closed Hip Twist', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Open Hip Twist', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Reverse Top', danceStyle: DanceStyle.rumba),
  StepSeedItem(
    name: 'Opening Out from Reverse Top',
    danceStyle: DanceStyle.rumba,
  ),
  StepSeedItem(name: 'Aida', danceStyle: DanceStyle.rumba),
  StepSeedItem(
    name: 'Spiral Turns (Spiral, Curl, Rope Spinning)',
    danceStyle: DanceStyle.rumba,
  ),
  StepSeedItem(name: 'Sliding Doors', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Fencing', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Three Threes', danceStyle: DanceStyle.rumba),
  StepSeedItem(name: 'Three Alemanas', danceStyle: DanceStyle.rumba),
  StepSeedItem(
    name: 'Hip Twists (Advanced, Continuous, Circular)',
    danceStyle: DanceStyle.rumba,
  ),

  // Paso Doble (pasoDoble - Paso doble)
  StepSeedItem(name: 'Sur Place', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Basic Movement', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(
    name: 'Chassés to Right or Left',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(name: 'Drag', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Deplacement (Attack)', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Promenade Link', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Promenade', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(
    name: 'Ecart (Fallaway Whisk)',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(name: 'Separation', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(
    name: "Separation with Lady's Caping Walks",
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(
    name: 'Fallaway Ending to Separation',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(name: 'Huit', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Sixteen', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(
    name: 'Promenade and Counter Promenade',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(name: 'Grand Circle', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Open Telemark', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'La Passe', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Banderillas', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Twist Turn', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Fallaway Reverse Turn', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Coup de Pique', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Left Foot Variation', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Spanish Lines', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Flamenco Taps', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Syncopated Separation', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(
    name: 'Travelling Spins from PP',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(
    name: 'Travelling Spins from CPP',
    danceStyle: DanceStyle.pasoDoble,
  ),
  StepSeedItem(name: 'Fregolina (Farol)', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Twists', danceStyle: DanceStyle.pasoDoble),
  StepSeedItem(name: 'Chassé Cape', danceStyle: DanceStyle.pasoDoble),

  // Jive (jive - Jive)
  StepSeedItem(name: 'Basic in Place', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Basic in Fallaway', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Fallaway Throwaway', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Link', danceStyle: DanceStyle.jive),
  StepSeedItem(
    name: 'Change of Places Right to Left',
    danceStyle: DanceStyle.jive,
  ),
  StepSeedItem(
    name: 'Change of Places Left to Right',
    danceStyle: DanceStyle.jive,
  ),
  StepSeedItem(name: 'Simple Spin', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'American Spin', danceStyle: DanceStyle.jive),
  StepSeedItem(
    name: 'Change of Hands Behind the Back',
    danceStyle: DanceStyle.jive,
  ),
  StepSeedItem(
    name: 'Promenade Walks (Quick and Slow)',
    danceStyle: DanceStyle.jive,
  ),
  StepSeedItem(name: 'Stop and Go', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Whip', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Throwaway Whip', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'The Windmill', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Spanish Arms', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Reverse Whip', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Miami Special', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Curly Whip', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Chicken Walks', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Mooch', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Toe Heel Swivels', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Flicks into Break', danceStyle: DanceStyle.jive),
  StepSeedItem(name: 'Rolling Off the Arm', danceStyle: DanceStyle.jive),
];

/// Seeds [initialStepSeeds] once per database, recording completion in
/// `app_settings` so deleted seeded steps are never re-inserted on restart.
Future<void> seedInitialSteps(AppDatabase db) async {
  if (initialStepSeeds.isEmpty) {
    return;
  }

  await db.transaction(() async {
    final flagRow = await (db.select(
      db.appSettings,
    )..where((row) => row.key.equals(_seedFlagKey))).getSingleOrNull();
    if (flagRow != null) {
      return;
    }

    final existingRows = await db.select(db.danceSteps).get();
    final existingKeys = existingRows
        .map((row) => _seedKey(row.danceStyle, row.name))
        .toSet();

    final now = DateTime.now().millisecondsSinceEpoch;
    final toInsert = <DanceStepsCompanion>[];

    for (final item in initialStepSeeds) {
      final trimmedName = item.name.trim();
      if (trimmedName.isEmpty) {
        continue;
      }

      final key = _seedKey(item.danceStyle, trimmedName);
      if (!existingKeys.add(key)) {
        continue;
      }

      toInsert.add(
        DanceStepsCompanion.insert(
          name: trimmedName,
          category: item.danceStyle.danceCategory,
          danceStyle: item.danceStyle,
          notesJson: Value(item.notesJson),
          notesPlainText: Value(item.notesPlainText),
          iconKey: Value(item.iconKey),
          isSeeded: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    if (toInsert.isNotEmpty) {
      await db.batch((batch) {
        batch.insertAll(db.danceSteps, toInsert);
      });
    }

    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: _seedFlagKey, value: 'true'),
        );
  });
}

String _seedKey(DanceStyle style, String name) =>
    '${style.name}\u0000${name.trim().toLowerCase()}';
