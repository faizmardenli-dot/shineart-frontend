# Backend Task: Contact Requests

## Feature
Implement a new backend endpoint and admin interface to retrieve and manage user-submitted contact forms, and expose them to the mobile app.

### Endpoint
GET /api/v1/customer/support-requests
- Purpose: Retrieve a paginated list of contact requests submitted by users via the "Contact Us" form.
- Response JSON:
```json
[
  {
    "id": "string",            // Unique request ID
    "email": "string",         // User email
    "phone": "string",         // User phone number
    "subject": "string",       // Form subject
    "message": "string",       // Form message
    "createdAt": "datetime"    // Submission timestamp
  },
  ...
]
```

### Requirements
- Authenticate and authorize only admin or support staff to access this endpoint.
- Support paging (limit, offset) and optional filters (e.g. date range).
- Implement appropriate error handling and status codes.

### Next Steps (Backend)
1. Define `SupportRequest` data model and database table.
2. Create repository/service method to fetch requests with pagination.
3. Expose the new GET API under `/api/v1/customer/support-requests`.
4. Write unit and integration tests for the new endpoint.
5. Update the admin panel UI to display the list of requests.

### Frontend Mobile App
Once the backend is ready:
- Add a new page under Support & Help named "Contact Requests".
- Fetch from GET `/api/v1/customer/support-requests` using the app constants.
- Display a list with email, phone, subject, and date. Tap to see full message.
