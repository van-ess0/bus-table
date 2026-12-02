// A network that answers from a list of [status, body] replies.
export function network(replies) {
    const requests = [];
    const http = (request, done) => {
        requests.push(request);
        const reply = replies.shift();
        if (!reply) throw new Error("no reply left for " + request.url);
        if (reply.error) done(reply.error, 0, "");
        else done(null, reply[0], typeof reply[1] === "string" ? reply[1] : JSON.stringify(reply[1]));
        return { abort() {} };
    };
    return { http, requests };
}

// Runs a callback style call whose fake network answers immediately.
export function run(call) {
    let outcome;
    call((error, result) => (outcome = { error, result }));
    if (!outcome) throw new Error("done was not called");
    return outcome;
}
