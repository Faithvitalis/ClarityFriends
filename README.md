# ClarityFriends

A simple social graph (friend-request) smart contract for the Stacks blockchain, written in Clarity v2.  
This contract enables users to send, accept, reject, and remove friend requests, with admin utilities and query helpers.

## Features

- **Send Friend Request:** Users can send requests to others.
- **Accept/Reject Request:** Recipients can accept or reject incoming requests.
- **Remove Friend:** Users can remove existing friends.
- **Admin Utility:** Contract owner can clear pending requests.
- **Query Helpers:** Read-only functions to check friendship and request status.

## Contract Overview

- **Contract Owner:** Set to `'SP000000000000000000002Q6VF78'` for admin actions.
- **Maps:**  
  - `friends`: Tracks established friendships.
  - `pending-requests`: Tracks pending friend requests.
- **Error Codes:**  
  - `u100`: Cannot friend yourself  
  - `u101`: Already friends  
  - `u102`: Request already sent  
  - `u103`: Incoming request exists  
  - `u200`: No pending request  
  - `u300`: No request to reject  
  - `u400`: Not friends  
  - `u500`: Unauthorized admin action

## Usage

### Main Functions

- `send-request(to)`  
  Send a friend request to another principal.

- `accept-request(from)`  
  Accept a pending friend request.

- `reject-request(from)`  
  Reject a pending friend request.

- `remove-friend(peer)`  
  Remove an existing friend.

- `admin-clear-pending(from, to)`  
  Admin-only: Clear a pending request.

### Query Helpers

- `am-i-friends-with(peer)`  
  Check if you are friends with a principal.

- `did-i-send(to)`  
  Check if you sent a request to a principal.

- `did-i-receive(from)`  
  Check if you received a request from a principal.

## Development

- Written for [Clarinet](https://github.com/clarinet/clarinet) testing and deployment.
- Line endings are set to LF (`* text=lf` in `.gitattributes`).
- Vendored files are marked for linguist in `.gitattributes`.
