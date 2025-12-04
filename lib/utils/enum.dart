enum BottomNavigationBarOptions { home, teams, message, notification }

enum ReminderType { empty, schedule, followup, task }

enum ScheduleType { empty, event, audioCall, videoCall }

enum CallStatus { none, callRunning, missCall, callDecline, callEnd, userBusy }

enum UserRank { bronze, silver, gold, platinum, diamond, elite }

/// Order status enum
enum OrderStatus {
  initiated,
  paymentConfirmed,
  paymentError,
  cancelled,
  preparing,
  readyToPickup,
  onTheWay,
  delivered;
}

/// Item status enum
enum ItemStatus {
  ordered,
  cancelled,
  returned;
}

/// Cash submission status enum
enum CashSubmissionStatus {
  submitted,
  approved,
  rejected;
}

/// Location type enum
enum LocationType {
  point;
}

/// Payment method type enum
enum PaymentMethodType {
  cod,
  card,
  upi,
  wallet,
  online;
}

// Add your custom enums here

