class ApiError {
  final String title;
  final String message;

  ApiError({this.title = "", this.message = ""});

  factory ApiError.unauthorized() => ApiError(
        title: "Unauthorized",
        message:
            "Sorry, it seems you don't have permission for this action. Please log in again or contact support if you need assistance.",
      );

  factory ApiError.noInternet() => ApiError(
      title: "No internet",
      message:
          "Oops! It looks like you're offline. Please check your internet connection.");

  factory ApiError.formatError() => ApiError(
      title: "Oops",
      message:
          "Invalid format received. Please try again later or contact support if the issue persists.");

  factory ApiError.parsingError() => ApiError(
      title: "Oops",
      message: "We couldn't process the information received. Please try again later.");

  factory ApiError.connectionError() => ApiError(
      title: "Connection timeout",
      message:
          "Oops, we're having trouble connecting to our servers. Please check your network connection and try again.");

  factory ApiError.serverError() => ApiError(
        title: "Server Error",
        message:
            "Something went wrong on our end. We're working to fix it. Please try again.",
      );

  factory ApiError.notFound() => ApiError(
        title: "Not Found",
        message:
            "Sorry, we couldn't find what you were looking for. It may no longer be available or the address might be incorrect.",
      );

  factory ApiError.unknown({String? title, String? message}) => ApiError(
    title: title ?? "Unknown Error",
        message: message != null && message.isNotEmpty
            ? message
            : "Something went wrong on our end. We're working to fix it. Please try again.",
      );

  factory ApiError.cancel({String? title, String? message}) => ApiError(
        title: title ?? "Cancel Request",
        message: message ?? "The request was manually cancelled by the user.",
      );
}

