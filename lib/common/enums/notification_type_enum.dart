enum NotificationType {
  general,
  message,
  order,
  orderPendingApproval,
  orderPendingSupervisorApproval,
  orderPendingManagerApproval,
  orderApproved,
  orderRejected
}

NotificationType? getNotificationTypeEnum(String? type){
  switch(type){
    case 'general':
      return NotificationType.general;
    case 'message':
      return NotificationType.message;
    case 'order':
      return NotificationType.order;
    // Three-tier approval workflow (Client -> Supervisor -> Manager)
    case 'order_pending_approval':
      return NotificationType.orderPendingApproval;
    case 'order_pending_supervisor_approval':
      return NotificationType.orderPendingSupervisorApproval;
    case 'order_pending_manager_approval':
      return NotificationType.orderPendingManagerApproval;
    case 'order_approved':
      return NotificationType.orderApproved;
    case 'order_rejected':
      return NotificationType.orderRejected;
  }
  return null;
}