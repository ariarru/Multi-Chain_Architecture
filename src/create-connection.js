"use strict";
//strict mode, praticamente mi blocca tute le variabili non utilizzate, avendo una compilazione più sicura
import { getFullnodeUrl, IotaClient } from '@iota/iota-sdk/client';
import { getFaucetHost, requestIotaFromFaucetV1 } from '@iota/iota-sdk/faucet';
import { NANOS_PER_IOTA } from '@iota/iota-sdk/utils';

// replace <YOUR_IOTA_ADDRESS> with your actual address, which is in the form 0x123...
const MY_ADDRESS = '0x4a3fa6d0379a30e2e156f9b43b1003ba5ea2a10edcffa7aa44a80e408d88ca88';



// Function to convert NANOS to IOTA
const balance = (balance) => {
    return Number.parseInt(balance.totalBalance) / Number(NANOS_PER_IOTA);
};


async function requestCredit(){

    let iotaClient = createConnection();

    // store the JSON representation for the IOTA the address owns before using faucet
    const iotaBefore = await iotaClient.getBalance({
        owner: MY_ADDRESS,
    });

    await requestIotaFromFaucetV1({
        // use getFaucetHost to make sure you're using correct faucet address
        // you can also just use the address (see IOTA TypeScript SDK Quick Start for values)
        host: getFaucetHost('devnet'),
        recipient: MY_ADDRESS,
    });

    // store the JSON representation for the IOTA the address owns after using faucet
    const iotaAfter = await iotaClient.getBalance({
        owner: MY_ADDRESS,
    });

    // Output result to console.
    console.log(
        `Balance before faucet: ${balance(iotaBefore)} IOTA. Balance after: ${balance(
            iotaAfter,
        )} IOTA. Hello, Ari!`,
    );

}



export function createConnection() {
    console.log("creating connection...")
    // create a new IotaClient object pointing to the network you want to use
    const iotaClient = new IotaClient({ url: getFullnodeUrl('devnet') });

    return iotaClient;

}


