// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'prod': 'https://your-prod-domain.com'
};

String get authToken => "'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiI2N2UyMjJhN2UzMzU0NDE1NjU5ZjcyY2YiLCJpYXQiOjE3NDQwNjE0MTIsImV4cCI6MTgzMDQ2MTQxMn0.HZ-mgLhbxu3Wz7BEA8U9l7cK53Vj_x1LfE31t7irEd4";

String get baseUrl => apiBaseUrls[environment]!;

String get epSignUp => "$baseUrl/UserLogin";
String get epLogin => "$baseUrl/UserLogin/login";
String get epTriviaJoinRound => "$baseUrl/trivia/{{roundId}}/join";
String get epTriviaGetCurrentRound => "$baseUrl/trivia/currentRound";
String get epSubmitAnswers => "$baseUrl/trivia/{{roundId}}/answers";
String get epTriviaAddFunds => '$baseUrl/wallet/add-funds';