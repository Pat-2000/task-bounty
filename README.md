# Task Bounty Smart Contract

A Clarity smart contract for managing task bounties on the Stacks blockchain. This contract allows users to create tasks with STX bounties, claim tasks, approve completed work, and cancel tasks with automatic refunds.

## Features

- **Create Task:** Any user can create a task and deposit a bounty.
- **Claim Task:** Workers can claim unclaimed tasks.
- **Approve Task:** Task creators can approve completed tasks and release the bounty to the worker.
- **Cancel Task:** Task creators can cancel unclaimed tasks and receive a refund.
- **Error Handling:** Robust error codes for validation and feedback.
- **Read-only Queries:** Functions to fetch task details and the current task counter.

## Contract Functions

| Function         | Description                                      |
|------------------|--------------------------------------------------|
| `create-task`    | Create a new task with a bounty (STX deposit)    |
| `claim-task`     | Claim an unclaimed, active task                  |
| `approve-task`   | Approve a claimed task and pay the bounty        |
| `cancel-task`    | Cancel an unclaimed, active task (refund bounty) |
| `get-task`       | Read-only: Get details of a specific task        |
| `get-task-counter` | Read-only: Get the current task counter        |

## Error Codes

| Code   | Meaning                       |
|--------|-------------------------------|
| `u100` | Invalid bounty                |
| `u101` | Task not active               |
| `u102` | Task already claimed          |
| `u103` | Unauthorized (not creator)    |
| `u104` | No worker to approve          |
| `u105` | Already approved              |
| `u106` | Already claimed (cannot cancel)|
| `u107` | Task not active (cannot cancel)|
| `u404` | Task not found                |

## Usage

1. **Deploy the contract** to the Stacks blockchain.
2. **Call `create-task`** with a bounty amount to create a new task.
3. **Workers call `claim-task`** to claim available tasks.
4. **Creators call `approve-task`** to approve and pay out the bounty.
5. **Creators can call `cancel-task`** to cancel and refund unclaimed tasks.

## File Structure

- `contracts/task-bounty.clar` — Main Clarity contract
- `.gitattributes` — Git configuration for linguist and line endings
- `tests/` — (Optional) Directory for contract tests

## Author

Cleaned and corrected for Clarity LSP.
