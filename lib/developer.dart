import 'user_session.dart';

/// The developer tools (Developer screen, Capture Lab, the dashboard's log and test buttons) are shown only on the developer's own SIM number
/// (+91 97737 32208). The number is read from the SIM at sign-in, so it cannot be typed; the name is not used because anyone can type a name.
/// This hides the tools from users; it is not a security boundary (a modified app could show them).
const developerNumber = '9773732208';

bool get isDeveloper => UserSession.mobileNumber == developerNumber;
