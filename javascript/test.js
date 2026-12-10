const JUSTCWASM = require('./justc.node.js');
(async()=>{return await require('./justc.js')})().then((JUSTC)=>{
    JUSTC.defineWASM(JUSTCWASM);
    console.log(typeof JUSTC, JUSTC, typeof JUSTC.initialize);
    JUSTC.initialize().then(()=>{
        JUSTC.execute(`
            local a is 123,
            local b is a + 123,
            local c : string = l<example>,
            local d = math.random().
        `).then((result)=>{
            console.log(JSON.stringify(result))
        })
    })
})

/*

const __justc__=require('./justc.node.js');
(async()=>{return await require('./justc.js')})().then(async(JUSTC)=>{
    // YOUR CODE HERE
});

*/
