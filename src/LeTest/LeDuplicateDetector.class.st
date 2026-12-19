Class {
	#name : 'LeDuplicateDetector',
	#superclass : 'Object',
	#category : 'LeTest-Runner',
	#package : 'LeTest',
	#tag : 'Runner'
}

{ #category : 'metrics' }
LeDuplicateDetector >> demo [

	| analyzer |

analyzer := LeDuplicateDetector new.

{
    #duplicationRate ->
        (analyzer analize: SimilarityExampleTest).

    #nearestNeighborSimilarity ->
        (analyzer nearestNeighborSimilarityFor: SimilarityExampleTest)
} asDictionary inspect.
]

{ #category : 'metrics' }
LeDuplicateDetector >> duplicationRate: aTestClass [

	| methods entities config |
	methods := aTestClass selectors
		           select: [ :selector | selector beginsWith: 'test' ]
		           thenCollect: [ :selector | aTestClass >> selector ].

	entities := methods collect: [ :method |
			            (FamixRepTestMethod named: method selector)
				            sourceAnchor: (FamixRepTestSourceTextAnchor source: method sourceCode);
				            yourself ].

	config := FamixRepConfiguration
		          sourcesCleaner: FamixRepSmalltalkCleaner new
		          minimumNumberOfReplicas: 2
		          ofLines: 2
		          ofCharacters: 20.

	FamixRepDetector runOn: entities with: config.

	^ entities isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ ((entities sum: #duplicationRate) / entities size) asFloat ]
]

{ #category : 'metrics' }
LeDuplicateDetector >> nearestNeighborSimilarityFor: aTestClass [

    | methods sources scores |

    methods := (aTestClass selectors select: [ :s |
        s beginsWith: 'test'
    ]) asArray collect: [ :s |
        aTestClass >> s
    ].

    sources := methods collect: [ :method |
        method ast body formattedCode
    ].

    sources size < 2 ifTrue: [ ^ nil ].

    scores := (1 to: sources size) collect: [ :i |
        | similarities |

        similarities := (1 to: sources size)
            reject: [ :j | i = j ]
            thenCollect: [ :j |
                self
                    similarityBetween: (sources at: i)
                    and: (sources at: j)
            ].

        similarities max
    ].

    ^ (scores sum / scores size) asFloat
]

{ #category : 'metrics' }
LeDuplicateDetector >> similarityBetween: sourceA and: sourceB [

    | distance maxLength |

    maxLength := sourceA size max: sourceB size.

    maxLength = 0 ifTrue: [ ^ 1.0 ].

    distance := AILevenshteinDistance new
        distanceBetween: sourceA
        and: sourceB.

    ^ (1 - (distance / maxLength)) asFloat
]
