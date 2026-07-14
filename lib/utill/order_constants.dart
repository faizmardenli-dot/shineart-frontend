class OrderConstants {
  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const processing = 'processing';
  static const outForDelivery = 'out_for_delivery';
  static const delivered = 'delivered';
  static const returned = 'returned';
  static const failed = 'failed';
  static const canceled = 'canceled';
  // Sub-account approval workflow: parent must approve before order flows normally.
  static const waitingForApproval = 'waiting_for_approval';

  static const selfPickUp = 'self_pickup';
  static const deliveryType = 'delivery';
  static const posType = 'pos';
}