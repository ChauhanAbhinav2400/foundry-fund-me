//SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./config.sol";

contract FundMeScript is Script {
    function run() external returns (FundMe) {
        (address pricefeed) = new HelperConfig().activeNetworkConfig();
        vm.startBroadcast();
        FundMe fundMe = new FundMe(pricefeed);
        vm.stopBroadcast();
        return fundMe;
    }
}
