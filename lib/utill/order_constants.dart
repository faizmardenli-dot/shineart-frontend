class OrderConstants {
  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const processing = 'processing';
  static const outForDelivery = 'out_for_delivery';
  static const delivered = 'delivered';
  static const returned = 'returned';
  static const failed = 'failed';
  static const canceled = 'canceled';
  // Three-tier approval workflow: Client -> Supervisor -> Manager.
  // Legacy single-tier status kept for backward compatibility with older orders.
  static const waitingForApproval = 'waiting_for_approval';
  static const waitingForSupervisorApproval = 'waiting_for_supervisor_approval';
  static const waitingForManagerApproval = 'waiting_for_manager_approval';

  static const selfPickUp = 'self_pickup';
  static const deliveryType = 'delivery';
  static const posType = 'pos';
}