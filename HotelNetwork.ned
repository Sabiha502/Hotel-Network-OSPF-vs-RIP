import inet.common.scenario.ScenarioManager;
import inet.networklayer.configurator.ipv4.Ipv4NetworkConfigurator;
import inet.node.ethernet.Eth100M;
import inet.node.ethernet.EthernetSwitch;
import inet.node.inet.Router;
import inet.node.inet.StandardHost;

network HotelNetwork
{
    parameters:
        int numFloors = default(6);
        int numGuestsPerFloor = default(5);
        int numLobbyGuests = default(3);
        @display("bgb=1300,1000");

    submodules:
        configurator: Ipv4NetworkConfigurator { @display("p=60,40"); }
        scenarioManager: ScenarioManager { @display("p=60,110"); }

        // Core routers
        routerServer: Router { @display("p=650,500"); }
        routerReception: Router { @display("p=650,330"); }

        // One router + one switch per floor (placed in a circle)
        routerFloor[numFloors]: Router { @display("p=650,500,ring,260"); }
        switchFloor[numFloors]: EthernetSwitch { @display("p=650,500,ring,370"); }

        // Hosts
        hostServer: StandardHost { @display("p=760,560;i=device/server"); }
        switchReception: EthernetSwitch { @display("p=520,270"); }
        hostLobby[numLobbyGuests]: StandardHost { @display("p=380,200,row,60;i=device/laptop"); }
        hostGuest[numFloors*numGuestsPerFloor]: StandardHost { @display("p=650,500,ring,460;i=device/laptop"); }

    connections:
        // ===== FULL MESH between all routers =====
        routerReception.ethg++ <--> Eth100M <--> routerServer.ethg++;
        for f=0..numFloors-1 {
            routerFloor[f].ethg++ <--> Eth100M <--> routerServer.ethg++;
            routerFloor[f].ethg++ <--> Eth100M <--> routerReception.ethg++;
        }
        for i=0..numFloors-1, for j=i+1..numFloors-1 {
            routerFloor[i].ethg++ <--> Eth100M <--> routerFloor[j].ethg++;
        }

        // ===== Floor router -> switch -> guests =====
        for f=0..numFloors-1 {
            routerFloor[f].ethg++ <--> Eth100M <--> switchFloor[f].ethg++;
        }
        for f=0..numFloors-1, for g=0..numGuestsPerFloor-1 {
            hostGuest[f*numGuestsPerFloor+g].ethg++ <--> Eth100M <--> switchFloor[f].ethg++;
        }

        // ===== Reception + Server =====
        routerReception.ethg++ <--> Eth100M <--> switchReception.ethg++;
        for i=0..numLobbyGuests-1 {
            hostLobby[i].ethg++ <--> Eth100M <--> switchReception.ethg++;
        }
        hostServer.ethg++ <--> Eth100M <--> routerServer.ethg++;
}