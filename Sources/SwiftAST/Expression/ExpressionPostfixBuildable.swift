@SyntaxNodeActor
public protocol ExpressionPostfixBuildable {
    var expressionToBuild: Expression { get }

    /// Creates a function call invocation postfix expression with this expression
    /// buildable
    func call(
        _ arguments: [FunctionCallArgument],
        type: SwiftType?,
        callableSignature: BlockSwiftType?
    ) -> PostfixExpression

    /// Creates a function call invocation postfix expression with this expression
    /// buildable with a sequence of unlabeled function argument expressions
    func call(
        _ unlabeledArguments: [Expression],
        type: SwiftType?,
        callableSignature: BlockSwiftType?
    ) -> PostfixExpression

    /// Creates a member access postfix expression with this expression buildable
    func dot(_ member: String, genericArguments: GenericArgumentClause?, argumentNames: [String]?, type: SwiftType?) -> PostfixExpression

    /// Creates a subscript access postfix expression with this expression buildable
    func sub(_ exp: Expression, type: SwiftType?) -> PostfixExpression

    /// Creates a subscript access postfix expression with this expression buildable
    func sub(expressions: [Expression], type: SwiftType?) -> PostfixExpression

    /// Creates a subscript access postfix expression with this expression buildable
    func sub(_ arguments: [FunctionCallArgument], type: SwiftType?) -> PostfixExpression
}

public extension ExpressionPostfixBuildable {
    func call() -> PostfixExpression {
        call([] as [FunctionCallArgument], type: nil, callableSignature: nil)
    }

    func call(_ arguments: [FunctionCallArgument]) -> PostfixExpression {
        call(arguments, type: nil, callableSignature: nil)
    }

    func call(_ unlabeledArguments: [Expression]) -> PostfixExpression {
        call(unlabeledArguments, type: nil, callableSignature: nil)
    }

    func call(
        _ unlabeledArguments: [Expression],
        callableSignature: BlockSwiftType?
    ) -> PostfixExpression {
        call(unlabeledArguments, type: nil, callableSignature: callableSignature)
    }

    func dot(_ member: String) -> PostfixExpression {
        dot(member, genericArguments: nil, argumentNames: nil, type: nil)
    }

    func dot(_ member: String, type: SwiftType?) -> PostfixExpression {
        dot(member, genericArguments: nil, argumentNames: nil, type: type)
    }

    func dot(_ member: String, genericArguments: GenericArgumentClause) -> PostfixExpression {
        dot(member, genericArguments: genericArguments, argumentNames: nil, type: nil)
    }

    func dot(_ member: String, argumentNames: [String]) -> PostfixExpression {
        dot(member, genericArguments: nil, argumentNames: argumentNames, type: nil)
    }

    func dot(_ member: String, genericArguments: GenericArgumentClause, argumentNames: [String]) -> PostfixExpression {
        dot(member, genericArguments: genericArguments, argumentNames: argumentNames, type: nil)
    }

    func sub(_ exp: Expression) -> PostfixExpression {
        sub(exp, type: nil)
    }

    func sub(expressions: [Expression]) -> PostfixExpression {
        sub(expressions: expressions, type: nil)
    }

    func sub(_ arguments: [FunctionCallArgument]) -> PostfixExpression {
        sub(arguments, type: nil)
    }
}

public extension ExpressionPostfixBuildable {
    func call(
        _ arguments: [FunctionCallArgument],
        type: SwiftType?,
        callableSignature: BlockSwiftType?
    ) -> PostfixExpression {
        let op = Postfix.functionCall(arguments: arguments)
        op.returnType = type
        op.callableSignature = callableSignature
        return .postfix(expressionToBuild, op)
    }

    /// Returns a postfix call with this expression as a function, and a series
    /// of unlabeled arguments as input.
    func call(
        _ unlabeledArguments: [Expression],
        type: SwiftType?,
        callableSignature: BlockSwiftType?
    ) -> PostfixExpression {
        let op = Postfix.functionCall(arguments: unlabeledArguments.map(FunctionCallArgument.unlabeled))
        op.returnType = type
        op.callableSignature = callableSignature

        return .postfix(expressionToBuild, op)
    }

    /// Creates a member access postfix expression with this expression
    func dot(_ member: String, genericArguments: GenericArgumentClause?, argumentNames: [String]?, type: SwiftType?) -> PostfixExpression {
        let op: MemberPostfix =
            MemberPostfix(
                name: member,
                genericArguments: genericArguments,
                argumentNames: argumentNames?.map { MemberPostfix.ArgumentName(identifier: $0) }
            )

        op.returnType = type

        return .postfix(expressionToBuild, op)
    }

    /// Creates a subscript access postfix expression with this expression
    func sub(_ exp: Expression, type: SwiftType?) -> PostfixExpression {
        let op = Postfix.subscript(exp)
        op.returnType = type

        return .postfix(expressionToBuild, op)
    }

    func sub(expressions: [Expression], type: SwiftType?) -> PostfixExpression {
        let op = Postfix.subscript(expressions: expressions)
        op.returnType = type

        return .postfix(expressionToBuild, op)
    }

    func sub(_ arguments: [FunctionCallArgument], type: SwiftType?) -> PostfixExpression {
        let op = Postfix.subscript(arguments: arguments)
        op.returnType = type

        return .postfix(expressionToBuild, op)
    }
}

extension Expression: ExpressionPostfixBuildable {
    public var expressionToBuild: Expression { self }
}
