# System Architecture

RetailGuard Trend EA follows a modular architecture where each component handles a specific responsibility.

## Components

### TrendEngine

Responsible for detecting market direction and generating entry signals.

Functions include:

* Trend detection using EMA alignment
* Pullback and momentum entry logic
* Market condition filtering

### ExecutionEngine

Handles trade execution and order management.

Responsibilities:

* Position sizing
* Stop loss and take profit calculation
* Order placement using CTrade
* Trade management

### RiskEngine

Provides account protection and trade permissions.

Features:

* Maximum drawdown monitoring
* Trade permission control
* Equity and balance checks

## Controller

RetailGuardTrendEA.mq5 acts as the controller that coordinates all engines during each market tick.
