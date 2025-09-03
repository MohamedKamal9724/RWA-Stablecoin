# RWA Tokenization Platform

> A project by Mohamed Kamal.

## 1. Introduction

This project provides a foundational smart contract framework for the tokenization of Real-World Assets (RWA) on the Ethereum blockchain. Built using the Foundry framework, it offers a robust and compliant implementation of an ERC20 token designed to represent ownership of off-chain assets, such as real estate, private equity, or art. 

The platform is engineered with regulatory compliance and operational security in mind, making it an ideal starting point for developing institutional-grade digital assets.

---

## 2. System Architecture

The system is composed of two primary smart contracts that work in tandem to ensure compliant and secure token operations:

* **`WhitelistToken.sol`**: The core ERC20 token contract. It enforces all transfer restrictions and business logic, such as fees and supply caps. It is responsible for querying the `ComplianceManager` before executing any transaction.
* **`ComplianceManager.sol`**: An `Ownable` contract that serves as the single source of truth for investor whitelisting. It maintains a registry of addresses that are authorized to hold and transact the token, effectively decoupling compliance management from the token's core logic.

This modular design enhances security and makes the system more adaptable to future regulatory requirements.

---

## 3. Core Features

* **ERC20 Compliance:** Fully compliant with the ERC20 token standard for seamless integration with wallets and decentralized exchanges.
* **Permissioned Access:** Token transfers are restricted to whitelisted addresses only, ensuring full compliance with KYC/AML regulations.
* **Role-Based Access Control:** Implements OpenZeppelin's `AccessControl` for granular permissions, separating the roles of token minter and contract pauser.
* **Pausable Functionality:** The contract administrator can pause all token transfers and minting activities in response to security events or regulatory orders.
* **Fixed Supply Cap:** The token is designed with a hard-coded maximum supply to prevent inflation and ensure scarcity.
* **Transactional Fees:** A built-in mechanism allows for a small fee to be collected on each transfer, which can be used to cover operational or compliance costs.

---

## 4. Prerequisites

* [Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
* [Foundry](https://book.getfoundry.sh/getting-started/installation)

---

