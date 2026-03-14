// Copyright (c) Mysten Labs, Inc.
// SPDX-License-Identifier: Apache-2.0

// Tests gas payment using coin reservations (drawing from address balance) combined
// with real coin objects. This tests "coin smashing" - combining address balance
// and owned coins into a single gas coin.

//# init --addresses test=0x0 --accounts A B --enable-address-balance-gas-payments --enable-accumulators --enable-coin-reservations

// View initial gas coin (object 0,0 is A's gas coin)
//# view-object 0,0

// Send funds to A's address balance so we can use coin reservations
//# programmable --sender A --inputs 50000000000 @A
//> 0: SplitCoins(Gas, [Input(0)]);
//> 1: sui::coin::into_balance<sui::sui::SUI>(Result(0));
//> 2: sui::balance::send_funds<sui::sui::SUI>(Result(1), Input(1));

//# create-checkpoint

// ============================================================================
// TEST 1: Use coin reservation alongside a real gas coin (smashing into address balance)
// This tests smashing: real coin (0,0) + coin_reservation(1000000000) = gas
// ============================================================================

//# programmable --sender A --gas-payment [object(0,0),coin_reservation(1000000000)]

// View gas coin after - should now contain value from coin plus reservation
//# view-object 0,0

// ============================================================================
// TEST 2: Split from Gas when using coin reservation
// ============================================================================

//# programmable --sender A --gas-payment [object(0,0),coin_reservation(500000000)] --inputs 100000 @B
//> 0: SplitCoins(Gas, [Input(0)]);
//> TransferObjects([Result(0)], Input(1))

// ============================================================================
// TEST 3: Merge into Gas when using coin reservation
// First create a coin to merge
// ============================================================================

//# programmable --sender A --inputs 200000 @A
//> 0: SplitCoins(Gas, [Input(0)]);
//> TransferObjects([Result(0)], Input(1))

// Now use coin reservation gas and merge that coin back into Gas
// The new coin is object(7,0) from the previous tx
//# programmable --sender A --gas-payment [object(0,0),coin_reservation(500000000)] --inputs object(7,0)
//> MergeCoins(Gas, [Input(0)])

// View gas coin - should have merged value
//# view-object 0,0

// ============================================================================
// TEST 4: Transfer Gas away when using coin reservation
// ============================================================================

// First top up address balance again
//# programmable --sender A --inputs 3000000000 @A
//> 0: SplitCoins(Gas, [Input(0)]);
//> 1: sui::coin::into_balance<sui::sui::SUI>(Result(0));
//> 2: sui::balance::send_funds<sui::sui::SUI>(Result(1), Input(1));

//# create-checkpoint

// Transfer the gas coin to B while paying with coin reservation only
//# programmable --sender A --gas-payment [coin_reservation(6000000000)] --inputs @B
//> TransferObjects([Gas], Input(0))

// ============================================================================
// TEST 5: Coin reservation only (no real coin objects)
// ============================================================================

// A no longer has a gas coin, use pure coin reservation
//# programmable --sender A --gas-payment [coin_reservation(6000000000)]

// ============================================================================
// TEST 6: Multiple coin reservations
// ============================================================================

//# programmable --sender A --gas-payment [coin_reservation(3000000000),coin_reservation(3000000000)] --inputs 1000 @B
//> 0: SplitCoins(Gas, [Input(0)]);
//> TransferObjects([Result(0)], Input(1))
