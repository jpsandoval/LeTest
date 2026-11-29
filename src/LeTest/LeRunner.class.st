Class {
	#name : 'LeRunner',
	#superclass : 'Object',
	#category : 'LeTest-Runner',
	#package : 'LeTest',
	#tag : 'Runner'
}

{ #category : 'coverage' }
LeRunner >> coverageFor: targetClass using: aTestCaseClasses [

	| result collector coverage |
	collector := CoverageCollector new.
	collector methods: targetClass methods , targetClass class methods.
	coverage := collector runOn: [ aTestCaseClasses do: [ :each | each buildSuiteFromLocalSelectors run ] ].
	result := LeCoverageResult new.
	result coverage: coverage percentage.
	result methods: (coverage methods collect: [ :m | m methodClass name , '>>' , m selector ]).
	result nodes: (coverage nodes collect: #printString).
	result notCoveredMethods: (coverage uncoveredMethods collect: [ :m | m methodClass name , '>>' , m selector ]).
	result notCoveredNodes: (coverage uncoveredNodes collect: #printString).
	^ result
]

{ #category : 'coverage' }
LeRunner >> mutationFor: targetClass using: aTestCaseClasses [

	| analysis mutationResult result |
	analysis := LeAnalysis new.
	analysis classesToMutate: { targetClass }.
	analysis testClasses: aTestCaseClasses.

	analysis run.
	mutationResult := analysis generalResult.
	result := LeMutationResult new.
	result mutationScore: mutationResult mutationScore.
	result allMutants: ((mutationResult particularResults collect: #mutant) collect: #printString).
	result aliveMutants: ((mutationResult aliveMutants collect: #mutant) collect: #printString).
	result terminatedMutants: ((mutationResult terminatedMutants collect: #mutant) collect: #printString).
	result killedMutants: ((mutationResult killedMutants collect: #mutant) collect: #printString).
	^ result
]

{ #category : 'coverage' }
LeRunner >> mutationFor: targetClass using: aTestCaseClasses with: aStream [

	| analysis mutationResult result |
	analysis := LeAnalysis new.
	analysis classesToMutate: { targetClass }.
	analysis testClasses: aTestCaseClasses. "analysis budget: (MTFixedNumberOfMutantsBudget for: 100). " "analysis logger: (LeLogger new
			 stream: aStream;
			 yourself)."
	analysis operators.
	analysis run.
	mutationResult := analysis generalResult.
	result := LeMutationResult new.
	result mutationScore: mutationResult mutationScore.
	result allMutants: ((mutationResult particularResults collect: #mutant) collect: #printString).
	result aliveMutants: ((mutationResult aliveMutants collect: #mutant) collect: #printString).
	result terminatedMutants: ((mutationResult terminatedMutants collect: #mutant) collect: #printString).
	result killedMutants: ((mutationResult killedMutants collect: #mutant) collect: #printString).
	^ result
]
