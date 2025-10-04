// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {FundMeScript} from "../script/FundMeScript.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    uint256 number = 0;
    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;
    
    function setUp() external {
        FundMeScript fundescript = new FundMeScript();
        fundMe = fundescript.run();
        number = 1;
        vm.deal(USER, STARTING_BALANCE);
    }

    function testdemo() public {
        assertEq(number, 1);
    }

    function testMinimumusdIsFive() public {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testownerIsMsgSender() public {
        assertEq(fundMe.i_owner(), msg.sender);
    }

    function testcheckVersion() public {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testfundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testfundSucceedsWithEnoughEth() public {
        vm.prank(USER);
        console.log(USER);
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testFundedUserAddedToFunderArray() public funded {
        address funder = fundMe.getFunder(0);
        //assert
        assertEq(funder, USER);
    }

    function testWithdrawWithSinglerFunder() public funded {
        uint256 startingBalanceOfOwner = fundMe.getOwner().balance;
        console.log(startingBalanceOfOwner);
        uint256 startingBalanceOfContract = address(fundMe).balance;
        console.log(startingBalanceOfContract);
        //act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //assert
        uint256 endingBalanceOfOwner = fundMe.getOwner().balance;
        console.log(endingBalanceOfOwner);
        uint256 endingBalanceOfContract = address(fundMe).balance;
        console.log(endingBalanceOfContract);
        assertEq(endingBalanceOfContract, 0);
        assertEq(startingBalanceOfContract + startingBalanceOfOwner, endingBalanceOfOwner);
    }

    function testWithdrawWithMultipleFunders() public funded {
        uint160 numbersOfFUnders = 10;
        uint160 startingIndex = 1;
        for (uint160 i = startingIndex; i < numbersOfFUnders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }
        uint256 startingBalanceOfOwner = fundMe.getOwner().balance;
        // console.log(startingBalanceOfOwner);
        uint256 startingBalanceOfContract = address(fundMe).balance;
        // console.log(startingBalanceOfContract);
        //act
        vm.txGasPrice(GAS_PRICE);
        uint256 startGas = gasleft();
        console.log(startGas);
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();
        uint256 endGas = gasleft();
        console.log(endGas);
        uint256 gasUsed = (startGas-endGas)*tx.gasprice;
        console.log(gasUsed);
        //assert

        uint256 endingBalanceOfOwner = fundMe.getOwner().balance;
        // console.log(endingBalanceOfOwner);
        uint256 endingBalanceOfContract = address(fundMe).balance;
        // console.log(endingBalanceOfContract);
        assertEq(endingBalanceOfContract, 0);
        assertEq(startingBalanceOfOwner + startingBalanceOfContract, endingBalanceOfOwner);
    }

     function testCheaperWithdrawWithMultipleFunders() public funded {
        uint160 numbersOfFUnders = 10;
        uint160 startingIndex = 1;
        for (uint160 i = startingIndex; i < numbersOfFUnders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }
        uint256 startingBalanceOfOwner = fundMe.getOwner().balance;
        // console.log(startingBalanceOfOwner);
        uint256 startingBalanceOfContract = address(fundMe).balance;
        // console.log(startingBalanceOfContract);
        //act
        vm.txGasPrice(GAS_PRICE);
        uint256 startGas = gasleft();
        console.log(startGas);
        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();
        uint256 endGas = gasleft();
        console.log(endGas);
        uint256 gasUsed = (startGas-endGas)*tx.gasprice;
        console.log(gasUsed);
        //assert

        uint256 endingBalanceOfOwner = fundMe.getOwner().balance;
        // console.log(endingBalanceOfOwner);
        uint256 endingBalanceOfContract = address(fundMe).balance;
        // console.log(endingBalanceOfContract);
        assertEq(endingBalanceOfContract, 0);
        assertEq(startingBalanceOfOwner + startingBalanceOfContract, endingBalanceOfOwner);
    }
}
