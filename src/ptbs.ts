import { Transaction } from "@iota/iota-sdk/transactions";
import { createConnection } from "./create-connection.js";

// https://docs.iota.org/developer/iota-101/transactions/ptb/building-programmable-transaction-blocks-ts-sdk 
const examplePackageId = 0;

let client = createConnection();
//...
// Setup Typescript SDK as normal.
const tx = new Transaction();
tx.moveCall({
    target: `${examplePackageId}::account::accept_payment`,
    arguments: [tx.object("0xcafe"), tx.object("0xc0ffee")]
});
const result = await client.signAndExecuteTransaction({
    transaction: tx,
    signer: 
});


//...