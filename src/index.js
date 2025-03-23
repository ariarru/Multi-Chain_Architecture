// index.js
import { createConnection }  from './create-connection.js';

console.log("let's see");

const connection = createConnection();

console.log("connection created");

console.log(connection);









/* Failed attempt to have a user interface

const outputDiv = document.getElementById('output');

if(!outputDiv){ 
    console.error("Output div not found");
}
const p1 = document.createElement('p'); // Create a new <p> element
console.log("let's see");
p1.innerText = "let's see"; // Set the text for the <p> element
outputDiv?.appendChild(p1);


// Now you can call it
const connection = createConnection();
const p2 = document.createElement('p'); // Create a new <p> element
console.log("connection created");
p2.innerText = "connection created"; // Set the text for the <p> element
outputDiv?.appendChild(p2);

const p3 = document.createElement('p'); // Create a new <p> element
console.log(connection);
p3.innerText = connection.toString(); // Set the text for the <p> element
outputDiv?.appendChild(p3); 

*/
