// ═══════════════════════════════════════════════════════════
// GLOBAL APP STATE  (in-memory singleton)
// ═══════════════════════════════════════════════════════════
class UserData {
  static final UserData _i = UserData._();
  factory UserData() => _i;
  UserData._();

  // ── Profile ──────────────────────────────────────────────
  String name     = '';   // empty until user registers
  String username = '';
  String phone    = '';
  String email    = '';
  String dob      = '';

  bool get hasProfile => name.isNotEmpty;

  // ── Admin check ───────────────────────────────────────────
  // The backend validates this server-side via ADMIN_EMAILS env variable.
  // This is only used to show/hide the UI button.
  static const _adminEmails = ['moarab550@gmail.com'];
  bool get isAdmin => _adminEmails.contains(email.toLowerCase());

  // ── Wallet ───────────────────────────────────────────────
  double balance = 50.0;

  // ── Saved payment details ─────────────────────────────────
  SavedCard?  savedCard;          // Visa/Mastercard
  String?     savedVodafoneNum;   // Vodafone Cash number
  String?     savedInstaPayNum;   // InstaPay number
  String?     savedFawryNum;      // Fawry reference number

  bool hasPaymentDetails(String method) {
    switch (method) {
      case 'Visa / Mastercard': return savedCard != null;
      case 'Vodafone Cash':     return savedVodafoneNum != null;
      case 'InstaPay':          return savedInstaPayNum != null;
      case 'Fawry':             return savedFawryNum != null;
      case 'PaySpot Wallet':    return true;
      default:                  return false;
    }
  }

  // ── Parking spots state ───────────────────────────────────
  // true = frozen/booked, false = available
  final Map<String, bool> spotBookedMap = {
    'A1': false, 'A2': false, 'A3': false,
    'B1': false,  'B2': false, 'B3': false,
  };

  bool isSpotBooked(String id) => spotBookedMap[id] ?? false;

  void freezeSpot(String id)   => spotBookedMap[id] = true;
  void releaseSpot(String id) => spotBookedMap[id] = false;

  // ── Active reservation ────────────────────────────────────
  ActiveReservation? activeReservation;

  // ── Helpers ───────────────────────────────────────────────
  void saveProfile({
    required String name, required String username,
    required String phone, required String email, required String dob,
  }) {
    this.name = name; this.username = username;
    this.phone = phone; this.email = email; this.dob = dob;
  }
}

// ── Saved card ────────────────────────────────────────────────
class SavedCard {
  final String holderName;
  final String last4;
  final String expiry;
  final String type; // Visa / Mastercard

  SavedCard({required this.holderName, required this.last4,
             required this.expiry,    required this.type});

  String get masked => '**** **** **** $last4';
  String get display => '$type  $masked  $expiry';
}

// ── Active reservation ────────────────────────────────────────
class ActiveReservation {
  final String spot;
  final String floor;
  final String location;
  final String vehicleType;
  final int    durationMinutes;
  final DateTime startTime;
  final double totalPaid;
  final String paymentMethod;

  ActiveReservation({
    required this.spot,        required this.floor,
    required this.location,    required this.vehicleType,
    required this.durationMinutes,
    required this.startTime,   required this.totalPaid,
    required this.paymentMethod,
  });

  Duration get elapsed   => DateTime.now().difference(startTime);
  Duration get remaining => Duration(minutes: durationMinutes) - elapsed;
  bool     get isExpired => remaining.isNegative;

  /// Extend is allowed at any time EXCEPT the last 15 minutes (dead zone)
  bool get canExtend =>
      !isExpired && remaining.inMinutes > 15;

  /// Price per 30-min extension block
  static const double extendPricePerBlock = 20.0;
}
