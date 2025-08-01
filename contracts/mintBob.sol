// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Importar ERC20 de OpenZeppelin para la creación de BOBs como un token ERC20
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

// Interfaz para interactuar con otros contratos de criptomonedas (USDT, ETH, BTC)
interface IUSDT {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IBTC {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract BobToken is ERC20 {
    address public owner;

    // Definir la stablecoin BOB
    constructor() ERC20("BOB Token", "BOB") {
        owner = msg.sender;
        _mint(msg.sender, 1000000 * 10 ** decimals()); // Mintar 1,000,000 de BOBs al dueño
    }

    // Función para transferir propiedad en el contrato (para administrador)
    function transferOwnership(address newOwner) public {
        require(msg.sender == owner, "Only the owner can transfer ownership");
        owner = newOwner;
    }

    // Función para mintear nuevos BOBs basados en un depósito de criptoactivo
    function mintBOBs(address to, uint256 amount) external {
        require(msg.sender == owner, "Only the owner can mint BOBs");
        _mint(to, amount);
    }
}

contract CriptoNFCWallet {

    BobToken public bobToken; // Instancia del token BOB
    address public owner;
    
    // Instancias de contratos de criptoactivos
    IUSDT public usdtContract;
    IBTC public btcContract;

    // Eventos para registrar depósitos
    event Deposit(address indexed user, uint256 amount, string asset);
    event MintBOBs(address indexed user, uint256 amountBOBs);

    // Constructor del contrato
    constructor(address _usdtAddress, address _btcAddress, address _bobTokenAddress) {
        owner = msg.sender;
        usdtContract = IUSDT(_usdtAddress);
        btcContract = IBTC(_btcAddress);
        bobToken = BobToken(_bobTokenAddress);
    }

    // Función para depositar USDT
    function depositUSDT(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        // Transferir USDT al contrato
        usdtContract.transferFrom(msg.sender, address(this), amount);
        
        // Calcular los BOBs equivalentes (por simplicidad 1:1 por ahora)
        uint256 bobAmount = amount;  // Aquí puedes aplicar una lógica de conversión real
        
        // Mintear BOBs para el usuario
        bobToken.mintBOBs(msg.sender, bobAmount);

        emit Deposit(msg.sender, amount, "USDT");
        emit MintBOBs(msg.sender, bobAmount);
    }

    // Función para depositar BTC
    function depositBTC(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        // Transferir BTC al contrato
        btcContract.transferFrom(msg.sender, address(this), amount);

        // Calcular los BOBs equivalentes (por simplicidad 1:1 por ahora)
        uint256 bobAmount = amount;  // Aquí puedes aplicar una lógica de conversión real

        // Mintear BOBs para el usuario
        bobToken.mintBOBs(msg.sender, bobAmount);

        emit Deposit(msg.sender, amount, "BTC");
        emit MintBOBs(msg.sender, bobAmount);
    }

    // Función para depositar ETH (se necesita un contrato ERC20 para ETH)
    function depositETH() public payable {
        require(msg.value > 0, "Amount must be greater than 0");

        // Lógica para calcular el monto de BOBs a mintear (por ejemplo, 1 ETH = 100 BOBs)
        uint256 bobAmount = msg.value * 100; // Establecer un ratio de conversión adecuado

        // Mintear BOBs para el usuario
        bobToken.mintBOBs(msg.sender, bobAmount);

        emit Deposit(msg.sender, msg.value, "ETH");
        emit MintBOBs(msg.sender, bobAmount);
    }

    // Función para ver el balance de BOBs del usuario
    function getBobBalance(address user) public view returns (uint256) {
        return bobToken.balanceOf(user);
    }
}
