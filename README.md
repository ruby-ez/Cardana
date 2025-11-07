# Cardana

## Overview

**Cardana** is a decentralized card trading game smart contract built in Clarity. It enables players to mint, trade, buy, and sell unique digital cards represented as NFTs. Each card carries individual attributes such as title, power, shield, tier, and type, allowing for both collection and gameplay value.

## Features

* **NFT-Based Cards:** Each card is minted as a non-fungible token (NFT) with unique stats and identifiers.
* **Admin Control:** Only the system admin can mint new cards.
* **Marketplace Trading:** Players can list, buy, and unlist cards securely within the contract.
* **Peer-to-Peer Trading:** Users can directly swap cards with one another.
* **Ownership Tracking:** Read-only functions provide access to card ownership and listing data.

## Data Structures

* **item (NFT):** Represents a unique collectible card.
* **item-stats (map):** Stores metadata including title, power, shield, tier, and type.
* **item-listings (map):** Holds marketplace listing details such as cost and vendor address.
* **next-item-id (var):** Tracks the incremental ID for new cards.

## Error Codes

* `u100`: Unauthorized admin-only action
* `u101`: User is not the item owner
* `u102`: Invalid card reference
* `u103`: Card already exists
* `u104`: Insufficient funds

## Key Functions

### Administrative

* **`create-card`**
  Creates a new NFT card with specified attributes. Only callable by the admin.

### Marketplace

* **`list-card`**
  Lists a player-owned card for sale on the marketplace.
* **`unlist-card`**
  Removes a listed card from the marketplace and returns it to the owner.
* **`buy-card`**
  Enables users to purchase listed cards using STX transfers.

### Player Trading

* **`trade-cards`**
  Facilitates direct, mutual exchange of NFTs between two players.

### Read-Only

* **`get-card-details`** – Retrieves stats of a specific card.
* **`get-market-listing`** – Shows details of a listed card.
* **`get-card-owner`** – Returns the current owner of a card.

## Summary

Cardana provides a complete decentralized ecosystem for digital card ownership and trading. By leveraging Clarity’s on-chain logic and secure NFT standards, it ensures transparent gameplay, immutable ownership records, and a trustless card trading environment.
