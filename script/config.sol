//SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract HelperConfig {

struct NetworkConfig{
    address priceFeed;
}

NetworkConfig public activeNetworkConfig;

constructor(){
if(block.chainid == 11155111){
    activeNetworkConfig = getSepoliaEthConfig();
}else{
    activeNetworkConfig = getAnvilEthConfig();
}
}

function getSepoliaEthConfig() public returns (NetworkConfig memory){
    activeNetworkConfig = NetworkConfig({
        priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
    });
    return activeNetworkConfig;
}

function getAnvilEthConfig() public returns (NetworkConfig memory){
    
}

}