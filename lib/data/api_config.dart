class ApiConfig {
/// Set false when the backend is reachable from the phone.
static const useFakeData = false;

/// Local Mac IP + SmartFoodBox.Api HTTP port.
static const baseUrl = 'http://192.168.1.117:5020';

static const deviceCode = 'box-01';

/// Credentials used to acquire JWT token from /api/auth/login.
static const loginEmailOrUserName = 'baran';
static const loginPassword = 'demo123';
}
