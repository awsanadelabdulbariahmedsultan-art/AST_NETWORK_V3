// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IERC20Swap {
    function transfer(address to, uint256 value) external returns (bool);
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

contract ASTSwap {
    uint256 public constant FEE_BPS = 30; // 0.30%
    bool private locked;

    struct Pool {
        address token0;
        address token1;
        uint256 reserve0;
        uint256 reserve1;
        uint256 totalShares;
        bool exists;
    }

    mapping(bytes32 => Pool) public pools;
    mapping(bytes32 => mapping(address => uint256)) public shares;

    event PoolCreated(bytes32 indexed poolId, address token0, address token1);
    event LiquidityAdded(bytes32 indexed poolId, address indexed provider, uint256 amt0, uint256 amt1, uint256 lp);
    event LiquidityRemoved(bytes32 indexed poolId, address indexed provider, uint256 amt0, uint256 amt1, uint256 lp);
    event Swapped(bytes32 indexed poolId, address indexed trader, address tokenIn, uint256 amtIn, uint256 amtOut);

    modifier nonReentrant() { require(!locked, "REENTRANT"); locked = true; _; locked = false; }

    function getPoolId(address a, address b) public pure returns (bytes32) {
        (address t0, address t1) = a < b ? (a, b) : (b, a);
        return keccak256(abi.encodePacked(t0, t1));
    }

    function createPool(address a, address b) external returns (bytes32 id) {
        require(a != b && a != address(0) && b != address(0), "BAD_PAIR");
        (address t0, address t1) = a < b ? (a, b) : (b, a);
        id = keccak256(abi.encodePacked(t0, t1));
        require(!pools[id].exists, "EXISTS");
        pools[id] = Pool(t0, t1, 0, 0, 0, true);
        emit PoolCreated(id, t0, t1);
    }

    function addLiquidity(bytes32 id, uint256 amt0, uint256 amt1) external nonReentrant returns (uint256 lp) {
        Pool storage p = pools[id];
        require(p.exists && amt0 > 0 && amt1 > 0, "BAD_ADD");
        require(IERC20Swap(p.token0).transferFrom(msg.sender, address(this), amt0), "PULL0");
        require(IERC20Swap(p.token1).transferFrom(msg.sender, address(this), amt1), "PULL1");
        if (p.totalShares == 0) { lp = amt0 < amt1 ? amt0 : amt1; }
        else {
            uint256 s0 = (amt0 * p.totalShares) / p.reserve0;
            uint256 s1 = (amt1 * p.totalShares) / p.reserve1;
            lp = s0 < s1 ? s0 : s1;
        }
        require(lp > 0, "ZERO_LP");
        p.reserve0 += amt0; p.reserve1 += amt1; p.totalShares += lp; shares[id][msg.sender] += lp;
        emit LiquidityAdded(id, msg.sender, amt0, amt1, lp);
    }

    function removeLiquidity(bytes32 id, uint256 lp) external nonReentrant returns (uint256 a0, uint256 a1) {
        Pool storage p = pools[id];
        require(p.exists && lp > 0 && shares[id][msg.sender] >= lp, "BAD_LP");
        a0 = (lp * p.reserve0) / p.totalShares;
        a1 = (lp * p.reserve1) / p.totalShares;
        shares[id][msg.sender] -= lp; p.totalShares -= lp;
        p.reserve0 -= a0; p.reserve1 -= a1;
        require(IERC20Swap(p.token0).transfer(msg.sender, a0), "OUT0");
        require(IERC20Swap(p.token1).transfer(msg.sender, a1), "OUT1");
        emit LiquidityRemoved(id, msg.sender, a0, a1, lp);
    }

    function getAmountOut(uint256 amtIn, uint256 resIn, uint256 resOut) public pure returns (uint256) {
        require(amtIn > 0 && resIn > 0 && resOut > 0, "BAD_RESERVES");
        uint256 f = amtIn * (10000 - FEE_BPS);
        return (f * resOut) / (resIn * 10000 + f);
    }

    function swap(bytes32 id, address tokenIn, uint256 amtIn, uint256 minOut) external nonReentrant returns (uint256 amtOut) {
        Pool storage p = pools[id];
        require(p.exists && (tokenIn == p.token0 || tokenIn == p.token1), "BAD_POOL");
        bool is0 = tokenIn == p.token0;
        (address tOut, uint256 resIn, uint256 resOut) = is0 ? (p.token1, p.reserve0, p.reserve1) : (p.token0, p.reserve1, p.reserve0);
        amtOut = getAmountOut(amtIn, resIn, resOut);
        require(amtOut >= minOut, "SLIPPAGE");
        require(IERC20Swap(tokenIn).transferFrom(msg.sender, address(this), amtIn), "PULL");
        if (is0) { p.reserve0 += amtIn; p.reserve1 -= amtOut; } else { p.reserve1 += amtIn; p.reserve0 -= amtOut; }
        require(IERC20Swap(tOut).transfer(msg.sender, amtOut), "SEND");
        emit Swapped(id, msg.sender, tokenIn, amtIn, amtOut);
    }
}
