Class {
	#name : 'LeAnalysis',
	#superclass : 'MTAnalysis',
	#category : 'LeTest-Runner',
	#package : 'LeTest',
	#tag : 'Runner'
}

{ #category : 'tests' }
LeAnalysis >> testCasesReferencesFrom: testClass [

	^ testClass buildSuiteFromLocalSelectors tests collect: [ :each | MTTestCaseReference for: each logger: logger ]
]
