// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract StitchedPunksShop is Ownable {
    
    // Адрес NFT контракта, которому разрешено вызывать функции
    address public nftContractAddress;

    // Храним статус: был ли панк с таким индексом уже выкуплен
    mapping(uint16 => bool) public isRedeemed;

    event PunkRedeemed(uint16 indexed punkIndex, address indexed byWho);

    constructor() Ownable(msg.sender) {}

    // Устанавливаем адрес NFT контракта (нужно вызвать после деплоя обоих контрактов)
    function setNftContractAddress(address _address) external onlyOwner {
        require(_address != address(0), "Invalid address");
        nftContractAddress = _address;
    }

    // Эта функция вызывается из StitchedPunksNFT при минте
    function updateOrderRedeemNFT(uint16 punkIndex) external {
        // Защита: функцию может вызвать только сам NFT контракт
        require(msg.sender == nftContractAddress, "Caller is not the NFT contract");
        
        // Проверка: нельзя выкупить один и тот же индекс дважды
        require(!isRedeemed[punkIndex], "Punk already redeemed");

        // Отмечаем как выкупленный
        isRedeemed[punkIndex] = true;

        emit PunkRedeemed(punkIndex, msg.sender);
    }

    // Пример функции покупки (для логики магазина)
    function buyPunkOrder(uint16 punkIndex) external payable {
        // Здесь могла бы быть логика приема оплаты (ETH или ERC20)
        require(msg.value >= 0.01 ether, "Not enough ETH");
        // Логика резервирования...
    }
    
    // Функция вывода средств владельцем
    function withdraw() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}