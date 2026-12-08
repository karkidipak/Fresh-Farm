class AppConstants {
  static const String appName = 'FreshFarm';
  static const String tagline = 'Fresh from Local Farms.';
  static const String slogan = 'GROW LOCAL • EAT FRESH';

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleFarmer = 'farmer';
  static const String roleAdmin = 'admin';

  // Categories
  static const List<String> categories = [
    'Vegetables',
    'Fruits',
    'Rice and Grains',
    'Meat',
    'Eggs',
    'Dairy',
    'Herbs',
    'Other Farm Products',
  ];

  // Units
  static const List<String> units = [
    'kg',
    'gram',
    'piece',
    'box',
    'bundle',
    'liter',
    'pack',
    'dozen',
  ];

  // Order Statuses
  static const String orderStatusPending = 'Pending';
  static const String orderStatusConfirmed = 'Confirmed';
  static const String orderStatusPreparing = 'Preparing';
  static const String orderStatusReadyForPickup = 'Ready for Pickup';
  static const String orderStatusShipped = 'Shipped';
  static const String orderStatusInTransit = 'In Transit';
  static const String orderStatusDelivered = 'Delivered';
  static const String orderStatusCancelled = 'Cancelled';
  static const String orderStatusRefundRequested = 'Refund Requested';
  static const String orderStatusRefunded = 'Refunded';

  // Harvest Statuses
  static const String harvestStatusPlanned = 'Planned';
  static const String harvestStatusGrowing = 'Growing';
  static const String harvestStatusReady = 'Ready for Harvest';
  static const String harvestStatusHarvested = 'Harvested';
  static const String harvestStatusSoldOut = 'Sold Out';

  // Delivery Types
  static const String deliveryTypePickup = 'Farm Pickup';
  static const String deliveryTypeLocal = 'Local Delivery';
  static const String deliveryTypeNationwide = 'Nationwide Shipping';

  // Complaint Reasons
  static const List<String> complaintReasons = [
    'Damaged product',
    'Spoiled product',
    'Wrong product',
    'Missing product',
    'Late delivery',
    'Other',
  ];
}
