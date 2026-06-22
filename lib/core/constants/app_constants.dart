class AppConstants {
  static const String appName = 'BookNest';
  static const String baseUrl = 'http://192.168.1.8:8000/api'; // Update this to your local IP for device testing
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String libraryIdKey = 'library_id';

  // API Endpoints
  static const String login = '/login';
  static const String logout = '/logout';
  static const String me = '/me';
  
  static const String bookLookup = '/books/lookup/barcode';
  static const String bookLookupExternal = '/books/lookup/external';
  static const String bookStorePending = '/books/pending';
  static const String userLookup = '/members/lookup/barcode';
  
  static const String issueBook = '/transactions/issue';
  static const String returnBook = '/transactions/return';
  static const String renewBook = '/transactions/renew';
  
  static const String books = '/books';
  static const String fines = '/fines';
  static const String memberHistory = '/members'; // Append /{id}
}
