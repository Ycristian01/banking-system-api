# Bank Integration API

## Overview

This API is designed to integrate with a banking system, allowing users to authenticate, fetch their accounts, and retrieve transaction data via web scraping. The application uses Ruby on Rails and relies on Devise for authentication.

## Authentication

This API uses JWT authentication implemented with Devise.

## Register

```POST /signup```


### Request Body:

```
{
  "user": {
    "email": "user@example.com",
    "name": "John"
    "password": "password",
  }
}
```


### Response:

``` 
{
    "status": {
        "code": 200,
        "message": "Signed up successfully."
    },
    "data": {
        "id": int,
        "email": "user@example.com",
        "name": "John"
    }
}
```

## Login:

```  POST /login ``` 

### Request Body

``` 
{
  "user": {
    "email": "user@example.com",
    "password": "password"
  }
}
``` 

### Response

``` 
{
    "status": {
        "code": 200,
        "message": "Logged in successfully.",
        "data": {
            "user": {
                "id": int,
                "email": "user@example.com",
                "name": "John"
            }
        }
    }
}
```

## Logout

```DELETE /logout```

### Headers

``` Authorization: Bearer your-jwt-token ```

### Response

```
{
    "status": 200,
    "message": "Logged out successfully."
}
```

## Endpoints for accounts

### Fetch Accounts from Bank API

```POST /accounts/refresh```

### Response

```
[
    {
        "account_number": "36e56efc74f2e93cdegft",
        "account_type": "USD Account",
        "currency": "USD",
        "current_balance": "10000.0",
        "available_balance": "10000.0"
    }

]
```

### List User Accounts (From DB)

```GET /accounts```

### Response

```
[
    {
        "account_number": "36e56efc74f2e93cdegft",
        "account_type": "USD Account",
        "current_balance": "10000.0",
        "available_balance": "10000.0"
    }

]
```

### Get Specific Account (From DB)

```GET /accounts/:account_number```

### Response

```
{
    "account_type": "EUR Account",
    "account_number": "3329a98ecaabbac901ec",
    "current_balance": "8000.0",
    "available_balance": "8000.0"
}
```
## Endpoints for transactions

### Fetch transactions from Bank API

```POST /transactions/refresh```

### Request body

```
{
    "account_number": "36e56efc74f2e93cdebd",
    "page": 2
}
```

### Response

```
[
    {
        "account_number": "36e56efc74f2e93cdegft",
        "account_type": "USD Account",
        "currency": "USD",
        "current_balance": "10000.0",
        "available_balance": "10000.0"
    }

]
```

### List account transactions (From DB)

```GET /transactions```

### Request params

```
:account_number
:start_date
:end_date

```

### Response

```
[
    {
        "reference_id": "40322d613ec29f9119ee",
        "transaction_type": "Credit",
        "status": "Completed",
        "amount": 31.39,
        "description": "Refund from Hansen Group",
        "date": "2025-03-12 23:44"
    },
    {
        "reference_id": "d6bcc6669b3011fbb7ef",
        "transaction_type": "Credit",
        "status": "Completed",
        "amount": 42.18,
        "description": "Payment received from Carl Grady DVM",
        "date": "2025-03-12 23:36"
    }
]
```

## Services Used

### AccountsScrapperService

- Logs into the bank and scrapes account information.

- Updates or creates accounts in the local database.

- Raises an error if the user is not in the dashboard.

### BankLoginService

- Authenticates the user with the bank.

- Extracts authentication cookies.

- Handles login failures.

### TransactionsScrapperService

- Scrapes transactions for a given account.

- Parses transaction data.

- Stores transactions in the database.

- Raises errors if attributes are missing.

## Error Handling

- 401 Unauthorized → Invalid or missing JWT token.

- 422 Unprocessable Entity → Scraping or bank request errors.

- 404 Not Found → Account or transactions not found.

## Running locally

```
bundle install
rails db:create db:migrate
rails server
```


