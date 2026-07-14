enum NotificationType {general, message, order, orderPendingApproval, orderApproved, orderRejected}

NotificationType? getNotificationTypeEnum(String? type){
  switch(type){
    case 'general':
      return NotificationType.general;
    case 'message':
      return NotificationType.message;
    case 'order':
      return NotificationType.order;
    // Sub-account approval workflow
    case 'order_pending_approval':
      return NotificationType.orderPendingApproval;
    case 'order_approved':
      return NotificationType.orderApproved;
    case 'order_rejected':
      return NotificationType.orderRejected;
  }
  return null;
}