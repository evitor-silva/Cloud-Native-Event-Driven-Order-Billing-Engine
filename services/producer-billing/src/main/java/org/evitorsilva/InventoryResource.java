package org.evitorsilva;

import jakarta.inject.Inject;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import org.eclipse.microprofile.reactive.messaging.Channel;
import org.eclipse.microprofile.reactive.messaging.Emitter;

@Path("/inventory")
public class InventoryResource {

    @Inject
    @Channel("inventory-out")
    Emitter<String> emitter;

    @GET
    @Produces(MediaType.TEXT_PLAIN)
    public String hello() {
        return "producer-billing inventory ok";
    }

    @POST
    @Consumes(MediaType.WILDCARD)
    public Response publicar(String payload) {
        emitter.send(payload);
        return Response.accepted().build();
    }
}
