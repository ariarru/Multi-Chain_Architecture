import { RawSigner } from '@iota/iota-sdk/';
import { Transaction } from "@iota/iota-sdk/transactions";
import {Ed25519Keypair} from "@iota/iota-sdk/keypairs/ed25519";
import { createConnection } from "./create-connection.js";
import { fromB64 } from "@mysten/bcs";

// Configuration
const INTELLIGIBLE_IDENTITY_PACKAGE_ID = "0xintelligible_identity_package_id"; // Replace with actual package ID
const MANAGE_DOCUMENTS_PACKAGE_ID = "0xmanage_documents_package_id"; // Replace with actual package ID

// DID constants
const ADMIN_DID = "did:iota:admin";
const USER_DID = "did:iota:user";

// Document constants
const DOCUMENT_HASH = "test_document_hash";
const DOCUMENT_ID = "test_document_123";
const COUNTRY = "IT";
const DOC_TYPE = "TestDocument";

// Initialize connection and signer
const client = createConnection();

// Helper function to create a new keypair and signer
function createSigner(privateKeyBase64: string) {
    const privateKey = fromB64(privateKeyBase64);
    const keypair = Ed25519Keypair.fromSecretKey(privateKey);
    return new RawSigner(keypair, client);
}

// 1. Create Admin Identity
async function createAdminIdentity(adminSigner: RawSigner) {
    console.log("Creating admin identity...");
    
    const tx = new Transaction();
    tx.moveCall({
        target: `${INTELLIGIBLE_IDENTITY_PACKAGE_ID}::intelligible_identity::new`,
        arguments: [
            tx.pure(ADMIN_DID, "string"),
            tx.object("0x6"), // Clock object
        ],
        typeArguments: []
    });

    try {
        const result = await adminSigner.signAndExecuteTransaction({
            transaction: tx,
            options: {
                showEffects: true,
                showEvents: true
            }
        });
        console.log("Admin identity created successfully:", result);
        return result.effects.created?.[0]?.reference?.objectId;
    } catch (error) {
        console.error("Error creating admin identity:", error);
        throw error;
    }
}

// 2. Create User Identity
async function createUserIdentity(userSigner: RawSigner) {
    console.log("Creating user identity...");
    
    const tx = new Transaction();
    tx.moveCall({
        target: `${INTELLIGIBLE_IDENTITY_PACKAGE_ID}::intelligible_identity::new_controlled`,
        arguments: [
            tx.pure(USER_DID, "string"),
            tx.object("0x6"), // Clock object
        ],
        typeArguments: []
    });

    try {
        const result = await userSigner.signAndExecuteTransaction({
            transaction: tx,
            options: {
                showEffects: true,
                showEvents: true
            }
        });
        console.log("User identity created successfully:", result);
        return result.effects.created?.[0]?.reference?.objectId;
    } catch (error) {
        console.error("Error creating user identity:", error);
        throw error;
    }
}

// 3. Create Document with Admin Identity
async function createDocument(adminSigner: RawSigner, adminIdentityId: string) {
    console.log("Creating document with admin identity...");
    
    const tx = new Transaction();
    
    // First, get the admin identity object
    const adminIdentity = tx.object(adminIdentityId);
    
    // Create a vector of allowed identities (just admin for now)
    const allowedIdentities = [adminIdentity];
    
    // Create document properties (empty for this example)
    const props = {};
    
    tx.moveCall({
        target: `${MANAGE_DOCUMENTS_PACKAGE_ID}::manage_documents::create_document`,
        arguments: [
            tx.pure(DOCUMENT_HASH, "vector<u8>"),
            tx.makeMoveVec({
                objects: allowedIdentities
            }),
            tx.pure(DOCUMENT_ID, "string"),
            tx.pure(COUNTRY, "string"),
            tx.pure(DOC_TYPE, "string"),
            tx.object("0x6"), // Clock object
            tx.pure(true, "bool"), // is_current_version
            tx.pure(props, "VecMap<String, String>")
        ],
        typeArguments: []
    });

    try {
        const result = await adminSigner.signAndExecuteTransaction({
            transaction: tx,
            options: {
                showEffects: true,
                showEvents: true
            }
        });
        console.log("Document created successfully:", result);
        return result.effects.created?.[0]?.reference?.objectId;
    } catch (error) {
        console.error("Error creating document:", error);
        throw error;
    }
}

// 4. Attempt to Access Document with User Identity
async function attemptAccessWithUser(userSigner: RawSigner, documentId: string) {
    console.log("Attempting to access document with user identity...");
    
    const tx = new Transaction();
    
    // Get the document wrapper
    const documentWrapper = tx.object(documentId);
    
    try {
        // This should fail with an access denied error
        const result = await userSigner.signAndExecuteTransaction({
            transaction: tx.moveCall({
                target: `${MANAGE_DOCUMENTS_PACKAGE_ID}::manage_documents::request_access_doc`,
                arguments: [documentWrapper],
                typeArguments: []
            }),
            options: {
                showEffects: true,
                showEvents: true
            }
        });
        
        console.log("Unexpected success accessing document:", result);
    } catch (error) {
        console.log("Access denied as expected:", error.message);
    }
}

// Main function to run the demo
async function main() {
    try {
        // Create signers for admin and user
        // In a real application, these would be securely loaded from environment variables or a key management system
        const adminSigner = createSigner("YOUR_ADMIN_PRIVATE_KEY");
        const userSigner = createSigner("YOUR_USER_PRIVATE_KEY");
        
        // 1. Create admin identity
        const adminIdentityId = await createAdminIdentity(adminSigner);
        
        // 2. Create user identity
        await createUserIdentity(userSigner);
        
        // 3. Create document with admin identity
        const documentId = await createDocument(adminSigner, adminIdentityId);
        
        // 4. Attempt to access document with user identity (should fail)
        if (documentId) {
            await attemptAccessWithUser(userSigner, documentId);
        }
        
    } catch (error) {
        console.error("Error in main execution:", error);
    }
}

// Run the demo
main().catch(console.error);